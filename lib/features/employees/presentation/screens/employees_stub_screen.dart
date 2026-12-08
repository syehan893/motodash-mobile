import 'package:flutter/material.dart';

import '../../../../shared/widgets/feature_stub.dart';

class EmployeesStubScreen extends StatelessWidget {
  const EmployeesStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeatureStubScreen(
      title: 'Employees',
      description: 'Add washers, assign branches, and review productivity — upcoming.',
    );
  }
}
