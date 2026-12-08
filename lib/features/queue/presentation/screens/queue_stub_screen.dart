import 'package:flutter/material.dart';

import '../../../../shared/widgets/feature_stub.dart';

class QueueStubScreen extends StatelessWidget {
  const QueueStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeatureStubScreen(
      title: 'Queue',
      description:
          'Walk-in queue, reorder, and call-next land in the next delivery wave.',
    );
  }
}
