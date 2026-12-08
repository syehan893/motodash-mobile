import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../../core/config/env.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../models/job_models.dart';

/// Realtime signal from Nest `/realtime` or local polling fallback.
sealed class QueueRealtimeEvent {
  const QueueRealtimeEvent();
}

/// Generic refresh tick (poll / reconnect / unknown payload).
final class QueueRealtimeTick extends QueueRealtimeEvent {
  const QueueRealtimeTick();
}

/// Server pushed a full queue snapshot (`queue.updated`).
final class QueueRealtimeSnapshot extends QueueRealtimeEvent {
  const QueueRealtimeSnapshot({
    required this.branchId,
    required this.jobs,
  });

  final String branchId;
  final List<JobDto> jobs;
}

/// Job-level change (`job.updated` / `job.status_changed`).
final class QueueRealtimeJobPatch extends QueueRealtimeEvent {
  const QueueRealtimeJobPatch({
    required this.branchId,
    required this.job,
  });

  final String branchId;
  final JobDto job;
}

abstract interface class QueueRealtimeClient {
  Stream<QueueRealtimeEvent> watch(String branchId);
  Future<void> dispose();
}

/// Socket.IO client for Nest namespace `/realtime` with JWT auth.
///
/// Falls back to polling when mock mode is on or the socket cannot connect.
final class QueueRealtimeClientImpl implements QueueRealtimeClient {
  QueueRealtimeClientImpl({
    required SecureTokenStorage tokenStorage,
    this.forcePolling = false,
    Duration pollInterval = const Duration(seconds: 4),
  })  : _tokenStorage = tokenStorage,
        _pollInterval = pollInterval;

  final SecureTokenStorage _tokenStorage;
  final bool forcePolling;
  final Duration _pollInterval;

  io.Socket? _socket;
  StreamController<QueueRealtimeEvent>? _controller;
  Timer? _pollTimer;
  String? _subscribedBranchId;

  @override
  Stream<QueueRealtimeEvent> watch(String branchId) {
    unawaited(_teardownSocket());
    _pollTimer?.cancel();
    _controller?.close();

    final controller = StreamController<QueueRealtimeEvent>.broadcast();
    _controller = controller;
    _subscribedBranchId = branchId;

    if (forcePolling || Env.forceMockApi) {
      _startPolling(controller);
      return controller.stream;
    }

    unawaited(_connectSocket(branchId, controller));
    return controller.stream;
  }

  Future<void> _connectSocket(
    String branchId,
    StreamController<QueueRealtimeEvent> controller,
  ) async {
    try {
      final token = await _tokenStorage.readAccessToken();
      if (token == null || token.isEmpty) {
        _startPolling(controller);
        return;
      }

      final url = _realtimeUrl();
      final socket = io.io(
        url,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'token': token})
            .enableForceNew()
            .disableAutoConnect()
            .build(),
      );
      _socket = socket;

      final connected = Completer<void>();
      socket.onConnect((_) {
        if (!connected.isCompleted) connected.complete();
      });
      socket.onConnectError((err) {
        if (!connected.isCompleted) {
          connected.completeError(err ?? 'connect error');
        }
      });

      socket.on('queue.updated', (data) {
        final event = _parseQueueUpdated(data);
        if (event != null && !controller.isClosed) {
          controller.add(event);
        } else if (!controller.isClosed) {
          controller.add(const QueueRealtimeTick());
        }
      });
      socket.on('job.updated', (data) {
        final event = _parseJobEvent(data);
        if (event != null && !controller.isClosed) {
          controller.add(event);
        } else if (!controller.isClosed) {
          controller.add(const QueueRealtimeTick());
        }
      });
      socket.on('job.status_changed', (data) {
        final event = _parseJobEvent(data);
        if (event != null && !controller.isClosed) {
          controller.add(event);
        } else if (!controller.isClosed) {
          controller.add(const QueueRealtimeTick());
        }
      });
      socket.onDisconnect((_) {
        if (!controller.isClosed) _startPolling(controller);
      });

      socket.connect();
      await connected.future.timeout(const Duration(seconds: 4));

      socket.emit('branch.subscribe', {'branchId': branchId});
      if (!controller.isClosed) controller.add(const QueueRealtimeTick());
    } catch (_) {
      await _teardownSocket();
      if (!controller.isClosed) _startPolling(controller);
    }
  }

  QueueRealtimeSnapshot? _parseQueueUpdated(dynamic data) {
    if (data is! Map) return null;
    final map = Map<String, dynamic>.from(data);
    final branchId =
        map['branchId']?.toString() ?? _subscribedBranchId ?? '';
    final raw = map['queue'];
    if (raw is! List) return null;
    final jobs = raw
        .whereType<Map>()
        .map((e) => JobDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return QueueRealtimeSnapshot(branchId: branchId, jobs: jobs);
  }

  QueueRealtimeJobPatch? _parseJobEvent(dynamic data) {
    if (data is! Map) return null;
    final map = Map<String, dynamic>.from(data);
    final branchId =
        map['branchId']?.toString() ?? _subscribedBranchId ?? '';
    final jobRaw = map['job'];
    if (jobRaw is! Map) return null;
    return QueueRealtimeJobPatch(
      branchId: branchId,
      job: JobDto.fromJson(Map<String, dynamic>.from(jobRaw)),
    );
  }

  void _startPolling(StreamController<QueueRealtimeEvent> controller) {
    _pollTimer?.cancel();
    if (!controller.isClosed) controller.add(const QueueRealtimeTick());
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      if (!controller.isClosed) controller.add(const QueueRealtimeTick());
    });
  }

  String _realtimeUrl() {
    final api = Uri.parse(Env.apiBaseUrl);
    // Strip `/api/v1` path — socket namespace is on the host root.
    return Uri(
      scheme: api.scheme,
      host: api.host,
      port: api.hasPort ? api.port : null,
      path: ApiEndpoints.realtimeNamespace,
    ).toString();
  }

  Future<void> _teardownSocket() async {
    final socket = _socket;
    _socket = null;
    if (socket == null) return;
    final branchId = _subscribedBranchId;
    if (branchId != null) {
      try {
        socket.emit('branch.unsubscribe', {'branchId': branchId});
      } catch (_) {}
    }
    socket.dispose();
  }

  @override
  Future<void> dispose() async {
    _pollTimer?.cancel();
    await _teardownSocket();
    await _controller?.close();
    _controller = null;
  }
}
