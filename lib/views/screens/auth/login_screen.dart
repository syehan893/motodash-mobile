import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motodash/app/themes/colors.dart';
//import 'package:motodash/views/cubits/login_cubit.dart';
import 'package:motodash/views/screens/auth/login_form.dart';
import 'package:motodash/views/widgets/base_layout.dart';
import 'package:motodash/views/widgets/button.dart';

import '../../cubits/cubit.dart';

class LoginSreen extends StatefulWidget {
  const LoginSreen({super.key});

  @override
  State<LoginSreen> createState() => _LoginSreenState();
}

class _LoginSreenState extends State<LoginSreen> {
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    var emailController = TextEditingController();
    var passwordController = TextEditingController();
    return BaseLayout(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Authentication successful")));
          } else if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.error?.message ?? '')));
          }
        },
        builder: (context, state) {
          return Form(
              key: _formKey,
              child: LoginForm(
                  emailController: emailController,
                  passwordController: passwordController));
        },
      
      ),

      footer: Padding(
        
       // padding: const EdgeInsets.symmetric(horizontal: 24),
        //padding: EdgeInsets.only(bottom: 200),
        padding: const EdgeInsets.only(bottom: 100),
        child: Button(
          width: MediaQuery.of(context).size.width - 48,
          title: 'Login',
          titelStyle: const TextStyle(fontWeight: FontWeight.bold),
          onTap: () {
            final isValid = _formKey.currentState!.validate();
            final email = emailController.text;
            final password = passwordController.text;
            if (isValid) {
              context.read<AuthCubit>().signIn(email, password);
            }
          },
          titleColor: MotoDashColors.background.b100,
        ),
      ),
      
    );
  }
}

// class LoginSreen extends StatefulWidget {
//   const LoginSreen({super.key});

//   @override
//   State<LoginSreen> createState() => _LoginSreenState();
// }

// class _LoginSreenState extends State<LoginSreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("kdkkd"),),
//     );
//   }
// }