import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:motodash/app/themes/colors.dart';
import 'package:motodash/gen/assets.gen.dart';
import 'package:motodash/views/cubits/login_cubit.dart';
import 'package:motodash/views/widgets/widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          Future.delayed(const Duration(seconds: 3), () {
            context.go('/login');
            //context.go('/');
          });
        }
        // Jika authenticated, navigasi ke home bisa juga ditambahkan di sini dengan delay.
      },
      child: Scaffold(
        backgroundColor: Color(0xff3B82F6),
        body: Center(
          child: Container(
            width: 239,
            height: 65,
            child: Row(
             // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  Assets.images.logoSplash.path,
                  // height: 65,
                  // width: 80,
                ),
                SizedBox(width: 12,),
                H1("MotoDash",color: Colors.white,variantStyle: VariantStyle.bold,),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
