import 'package:flutter/material.dart';

import '../../../../shared/widgets/feature_stub.dart';

class JobStubScreen extends StatelessWidget {
  const JobStubScreen({super.key, this.title = 'Jobs'});

  final String title;

  @override
  Widget build(BuildContext context) {
    return FeatureStubScreen(
      title: title,
      description:
          'Vehicle intake, services, status flow, and cash completion are next.',
    );
  }
}
