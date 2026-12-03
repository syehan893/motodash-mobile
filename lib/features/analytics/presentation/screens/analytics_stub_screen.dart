import 'package:flutter/material.dart';

import '../../../../shared/widgets/feature_stub.dart';

class AnalyticsStubScreen extends StatelessWidget {
  const AnalyticsStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeatureStubScreen(
      title: 'Analytics',
      description: 'Owner analytics by day, branch, washer, and service — upcoming.',
    );
  }
}
