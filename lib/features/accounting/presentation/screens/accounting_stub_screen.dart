import 'package:flutter/material.dart';

import '../../../../shared/widgets/feature_stub.dart';

class AccountingStubScreen extends StatelessWidget {
  const AccountingStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeatureStubScreen(
      title: 'Accounting export',
      description: 'CSV revenue export will be available after jobs and payments.',
    );
  }
}
