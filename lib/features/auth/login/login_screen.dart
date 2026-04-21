import 'package:evently_sat_online/core/resources/assets_manager.dart';
import 'package:evently_sat_online/core/resources/colors_manager.dart';
import 'package:evently_sat_online/core/routes_manager/routes_manager.dart';
import 'package:evently_sat_online/core/ui_utils/dialog_utils.dart';
import 'package:evently_sat_online/core/utils/validator.dart';
import 'package:evently_sat_online/core/widgets/custom_elevated_button.dart';
import 'package:evently_sat_online/core/widgets/custom_text_button.dart';
import 'package:evently_sat_online/core/widgets/custom_text_form_field.dart';
import 'package:evently_sat_online/firebase/firebase_service.dart';
import 'package:evently_sat_online/l10n/app_localizations.dart';
import 'package:evently_sat_online/model/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool securePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  late AppLocalizations appLocalizations = AppLocalizations.of(context)!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: REdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(ImageAssets.evenltyLogo, color: ColorsManager.blue),

                Text(
                  appLocalizations.login_to_your_account,
                  style: Theme
                      .of(context)
                      .textTheme
                      .headlineLarge,
                ),
                SizedBox(height: 24.h),

                CustomTextFormField(
                  validator: Validator.validateEmail,
                  controller: _emailController,
                  hintText: appLocalizations.enter_your_email,
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                SizedBox(height: 16.h),

                CustomTextFormField(
                  isSecure: securePassword,
                  validator: Validator.validatePassword,
                  controller: _passwordController,
                  hintText: appLocalizations.enter_your_password,
                  prefixIcon: Icon(Icons.lock_clock_outlined),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        securePassword = !securePassword; // f
                      });
                    },
                    icon: Icon(
                      securePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                CustomTextButton(
                  title: appLocalizations.forget_password,
                  align: TextAlign.end,
                ),

                SizedBox(height: 47.h),
                CustomElevatedButton(
                  title: appLocalizations.login,
                  onClick: _login,
                ),
                SizedBox(height: 47.h),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      appLocalizations.dont_have_an_account,
                      style: Theme
                          .of(context)
                          .textTheme
                          .labelMedium,
                    ),
                    CustomTextButton(
                      title: appLocalizations.sing_up,
                      onTap: () {
                        Navigator.pushReplacementNamed(
                          context,
                          RoutesManager.register,
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: 21.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      appLocalizations.or,
                      style: TextStyle(
                        color: Color(0xff0E3A99),
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      side: const BorderSide(
                        color: Color(0xFFF0F0F0),
                        width: 1.5,
                      ),
                    ),
                  ),
                  onPressed: () {
                    _loginWithGoogle();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/images/google_logo.png",
                        height: 24.h,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        appLocalizations.login_with_google,
                        style: TextStyle(
                          color: const Color(0xFF10439F),
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _login() async {
    // if(_formKey.currentState?.validate() == false)return ;
    try {
      DialogUtils.showLoading(context, dismissible: false);
      UserCredential credential = await FirebaseService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
      UserModel.currentUser = await FirebaseService.getUserFromFirStore(
        credential.user!.uid,
      );
      DialogUtils.hideDialog(context);
      DialogUtils.showToastMessage(
        message: "User Logged-In Successfully",
        bgColor: Colors.green,
      );
      Navigator.pushReplacementNamed(context, RoutesManager.homeScreen);
    } on FirebaseAuthException catch (_) {
      DialogUtils.hideDialog(context);
      DialogUtils.showToastMessage(
        message: "Wrong email or password",
        bgColor: Colors.red,
      );
    } catch (exception) {
      DialogUtils.hideDialog(context);
      DialogUtils.showToastMessage(
        message: exception.toString(),
        bgColor: Colors.red,
      );
    }
  }

  void _loginWithGoogle() async {
    DialogUtils.showLoading(context, dismissible: false);
    try {
      GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        Navigator.pop(context);
        return;
      }

      GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      Navigator.pop(context);
      if (userCredential.user != null) {
        Navigator.pushReplacementNamed(context, RoutesManager.homeScreen);
      }
    } catch (exception) {
      DialogUtils.hideDialog(context);
      DialogUtils.showToastMessage(
        message: exception.toString(),
        bgColor: Colors.red,
      );
    }
  }
}
