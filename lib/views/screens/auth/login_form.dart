import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motodash/app/themes/colors.dart';
import 'package:motodash/core/helpers/utils.dart';
import 'package:motodash/views/widgets/widget.dart';

import '../../../gen/assets.gen.dart';

class LoginForm extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const LoginForm(
      {super.key,
      required this.emailController,
      required this.passwordController});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 100),
      child: Padding(
        // padding: const EdgeInsets.fromLTRB(16, 231, 16, 0),
        padding: const EdgeInsets.symmetric(vertical: 100),
        child: Column(
          children: [
            Container(
              width: 239,
              height: 65,
              child: Row(
                // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    Assets.images.logo.path,
                  ),
                  SizedBox(
                    width: 12,
                  ),
                  H1(
                    "MotoDash",
                    color: MotoDashColors.primary.p100,
                    variantStyle: VariantStyle.bold,
                    variantSize: VariantSize.big,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
            TextInputMotodash(
              margin: const EdgeInsets.only(top: 20),
              controller: emailController,
              label: 'Email',
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (Util.falsyChecker(value)) {
                  return 'Email is not valid';
                }
                return null;
              },
              hintText: 'Email Addres',
              prefix: Icon(Icons.email_outlined),
            ),
            SizedBox(height: 24),
            TextInputMotodash(
              controller: passwordController,
              label: 'Password',
              keyboardType: TextInputType.visiblePassword,
              obscureText: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              hintText: 'Enter Password',
              prefix: Icon(Icons.lock_outline),
            ),
          ],
        ),
      ),
    );
  }
}
