// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/utils/routes.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_application_1/services/auth_services.dart';

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});

//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   // Brand colors (kept inside this file so no extra import is needed)
//   static const Color navy = Color(0xFF101828);
//   static const Color blue = Color(0xFF2563EB);
//   static const Color sky = Color(0xFF38BDF8);
//   static const Color greyText = Color(0xFF667085);

//   String name = "";
//   bool changeButton = false;
//   bool hidePassword = true;
//   bool isGoogleLoading = false;
//   final _formKey = GlobalKey<FormState>();

//   Future<void> signInWithGoogle() async {
//     setState(() {
//       isGoogleLoading = true;
//     });

//     try {
//       final userCredential = await AuthService().signInWithGoogle();

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Welcome ${userCredential.user?.displayName ?? "User"}!',
//           ),
//         ),
//       );

//       Navigator.pushReplacementNamed(context, MyRoutes.homeRoute);
//     } catch (e) {
//       if (!mounted) return;

//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text('Google login failed: $e')));
//     } finally {
//       if (mounted) {
//         setState(() {
//           isGoogleLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> moveToHome(BuildContext context) async {
//     if (_formKey.currentState!.validate()) {
//       setState(() {
//         changeButton = true;
//       });
//       await Future.delayed(const Duration(seconds: 1));

//       if (!context.mounted) return;
//       await Navigator.pushNamed(context, MyRoutes.homeRoute);
//       if (!mounted) return;
//       setState(() {
//         changeButton = false;
//       });
//     }
//   }

//   void forgotPassword(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text("Reset password"),
//         content: const TextField(
//           keyboardType: TextInputType.emailAddress,
//           decoration: InputDecoration(
//             hintText: "Enter your email",
//             prefixIcon: Icon(Icons.email_outlined),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(dialogContext);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Reset link sent (demo)")),
//               );
//             },
//             child: const Text("Send link"),
//           ),
//         ],
//       ),
//     );
//   }

//   // Same rounded look for both text fields.
//   InputDecoration fieldDecoration({
//     required String hint,
//     required String label,
//     required IconData icon,
//     Widget? suffix,
//   }) {
//     return InputDecoration(
//       hintText: hint,
//       labelText: label,
//       prefixIcon: Icon(icon, color: greyText),
//       suffixIcon: suffix,
//       filled: true,
//       fillColor: const Color(0xFFF2F4F9),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(16),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(16),
//         borderSide: const BorderSide(color: blue, width: 1.5),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(16),
//         borderSide: const BorderSide(color: Colors.redAccent),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(16),
//         borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;
//     final bannerHeight = (screenHeight * 0.34).clamp(250.0, 330.0);

//     return Material(
//       color: navy,
//       child: SingleChildScrollView(
//         child: Column(
//           children: [
//             // ---------- Top banner: logo + electronics illustration ----------
//             Container(
//               height: bannerHeight,
//               width: double.infinity,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [navy, Color(0xFF1D3A8A)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: SafeArea(
//                 bottom: false,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: blue,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(
//                             Icons.bolt,
//                             color: Colors.white,
//                             size: 26,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Text(
//                           "TechNova",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 28,
//                             fontWeight: FontWeight.w800,
//                             fontFamily: GoogleFonts.lato().fontFamily,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 130,
//                       width: 270,
//                       child: Stack(
//                         alignment: Alignment.center,
//                         children: [
//                           Container(
//                             width: 130,
//                             height: 130,
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: sky.withValues(alpha: 0.18),
//                             ),
//                           ),
//                           const Icon(
//                             Icons.laptop_mac,
//                             size: 84,
//                             color: Colors.white,
//                           ),
//                           Align(
//                             alignment: const Alignment(-1, 0.5),
//                             child: floatingIcon(Icons.smartphone),
//                           ),
//                           Align(
//                             alignment: const Alignment(1, -0.6),
//                             child: floatingIcon(Icons.headphones),
//                           ),
//                           Align(
//                             alignment: const Alignment(0.75, 0.95),
//                             child: floatingIcon(Icons.watch),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const Text(
//                       "Next-gen electronics, delivered.",
//                       style: TextStyle(color: sky, fontSize: 13),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // ---------- White form sheet ----------
//             Container(
//               width: double.infinity,
//               constraints: BoxConstraints(
//                 minHeight: screenHeight - bannerHeight,
//               ),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//               ),
//               padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
//               child: Center(
//                 child: ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 460),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Your original "Welcome $name" idea, kept.
//                         Text(
//                           name.isEmpty ? "Welcome Back" : "Welcome $name",
//                           style: TextStyle(
//                             fontSize: 26,
//                             fontWeight: FontWeight.bold,
//                             color: navy,
//                             fontFamily: GoogleFonts.lato().fontFamily,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         const Text(
//                           "Sign in to continue shopping the latest tech.",
//                           style: TextStyle(color: greyText),
//                         ),
//                         const SizedBox(height: 24),
//                         TextFormField(
//                           keyboardType: TextInputType.emailAddress,
//                           textInputAction: TextInputAction.next,
//                           decoration: fieldDecoration(
//                             hint: "Enter username or email",
//                             label: "Username / Email",
//                             icon: Icons.person_outline,
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Username cannot be empty';
//                             }
//                             return null;
//                           },
//                           onChanged: (value) {
//                             name = value;
//                             setState(() {});
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         TextFormField(
//                           obscureText: hidePassword,
//                           textInputAction: TextInputAction.done,
//                           decoration: fieldDecoration(
//                             hint: "Enter password",
//                             label: "Password",
//                             icon: Icons.lock_outline,
//                             suffix: IconButton(
//                               icon: Icon(
//                                 hidePassword
//                                     ? Icons.visibility_off_outlined
//                                     : Icons.visibility_outlined,
//                                 color: greyText,
//                               ),
//                               onPressed: () {
//                                 setState(() {
//                                   hidePassword = !hidePassword;
//                                 });
//                               },
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Password cannot be empty';
//                             } else if (value.length < 6) {
//                               return 'Password must be at least 6 characters long';
//                             }
//                             return null;
//                           },
//                         ),
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: TextButton(
//                             onPressed: () => forgotPassword(context),
//                             child: const Text("Forgot Password?"),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         // Your original InkWell + AnimatedContainer button,
//                         // now full-width with a loading spinner.
//                         LayoutBuilder(
//                           builder: (context, constraints) {
//                             return Center(
//                               child: InkWell(
//                                 borderRadius: BorderRadius.circular(
//                                   changeButton ? 28 : 16,
//                                 ),
//                                 onTap: changeButton
//                                     ? null
//                                     : () => moveToHome(context),
//                                 child: AnimatedContainer(
//                                   duration: const Duration(milliseconds: 400),
//                                   curve: Curves.easeInOut,
//                                   width: changeButton
//                                       ? 56
//                                       : constraints.maxWidth,
//                                   height: 56,
//                                   alignment: Alignment.center,
//                                   decoration: BoxDecoration(
//                                     color: blue,
//                                     borderRadius: BorderRadius.circular(
//                                       changeButton ? 28 : 16,
//                                     ),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: blue.withValues(alpha: 0.35),
//                                         blurRadius: 14,
//                                         offset: const Offset(0, 6),
//                                       ),
//                                     ],
//                                   ),
//                                   child: changeButton
//                                       ? const SizedBox(
//                                           width: 24,
//                                           height: 24,
//                                           child: CircularProgressIndicator(
//                                             strokeWidth: 2.5,
//                                             color: Colors.white,
//                                           ),
//                                         )
//                                       : const Text(
//                                           "Login",
//                                           style: TextStyle(
//                                             color: Colors.white,
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                         ),
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                         const SizedBox(height: 22),
//                         const Row(
//                           children: [
//                             Expanded(child: Divider()),
//                             Padding(
//                               padding: EdgeInsets.symmetric(horizontal: 12),
//                               child: Text(
//                                 "or continue with",
//                                 style: TextStyle(color: greyText, fontSize: 12),
//                               ),
//                             ),
//                             Expanded(child: Divider()),
//                           ],
//                         ),
//                         const SizedBox(height: 18),
//                         // Google button: frontend demo only.

//                         // Google Sign-In button
//                         SizedBox(
//                           width: double.infinity,
//                           height: 54,
//                           child: OutlinedButton.icon(
//                             style: OutlinedButton.styleFrom(
//                               foregroundColor: navy,
//                               side: const BorderSide(color: Color(0xFFD0D5DD)),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(16),
//                               ),
//                             ),
//                             onPressed: isGoogleLoading
//                                 ? null
//                                 : signInWithGoogle,
//                             icon: isGoogleLoading
//                                 ? const SizedBox(
//                                     height: 20,
//                                     width: 20,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                     ),
//                                   )
//                                 : const Text(
//                                     "G",
//                                     style: TextStyle(
//                                       fontSize: 20,
//                                       fontWeight: FontWeight.w800,
//                                       color: blue,
//                                     ),
//                                   ),
//                             label: const Text("Continue with Google"),
//                           ),
//                         ),

//                         const SizedBox(height: 22),
//                         // Sign Up link -> Register page
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Text("Don't have an account?"),
//                             TextButton(
//                               onPressed: () => Navigator.pushNamed(
//                                 context,
//                                 MyRoutes.registerRoute,
//                               ),
//                               child: const Text(
//                                 "Sign Up",
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w700,
//                                   color: blue,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Small round icon used in the banner illustration.
//   Widget floatingIcon(IconData icon) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.white.withValues(alpha: 0.12),
//       ),
//       child: Icon(icon, color: sky, size: 26),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_services.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Brand colors (kept inside this file so no extra import is needed)
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color sky = Color(0xFF38BDF8);
  static const Color greyText = Color(0xFF667085);

  String name = "";
  bool changeButton = false;
  bool hidePassword = true;
  bool isGoogleLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> signInWithGoogle() async {
    setState(() {
      isGoogleLoading = true;
    });

    try {
      // 1) Sign in with Google through Firebase
      final userCredential = await AuthService().signInWithGoogle();

      // 2) Send the Firebase token to our API -> user is saved in MariaDB
      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null) throw Exception('Could not read the Google token');
      final user = await ApiService.instance.googleLogin(idToken);

      if (!mounted) return;
      showMessage('Welcome ${user['name'] ?? "User"}!');
      Navigator.pushReplacementNamed(context, MyRoutes.homeRoute);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      showMessage('Google login failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          isGoogleLoading = false;
        });
      }
    }
  }

  // Email + password login against the MariaDB users table (through the API).
  Future<void> moveToHome(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      changeButton = true;
    });

    try {
      await ApiService.instance.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, MyRoutes.homeRoute);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        changeButton = false;
      });
      showMessage(e.message);
    }
  }

  void forgotPassword(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Reset password"),
        content: const TextField(
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: "Enter your email",
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Reset link sent (demo)")),
              );
            },
            child: const Text("Send link"),
          ),
        ],
      ),
    );
  }

  // Same rounded look for both text fields.
  InputDecoration fieldDecoration({
    required String hint,
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      prefixIcon: Icon(icon, color: greyText),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF2F4F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: blue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bannerHeight = (screenHeight * 0.34).clamp(250.0, 330.0);

    return Scaffold(
      backgroundColor: navy,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------- Top banner: logo + electronics illustration ----------
            Container(
              height: bannerHeight,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [navy, Color(0xFF1D3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.bolt,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "TechNova",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFamily: GoogleFonts.lato().fontFamily,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 130,
                      width: 270,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: sky.withValues(alpha: 0.18),
                            ),
                          ),
                          const Icon(
                            Icons.laptop_mac,
                            size: 84,
                            color: Colors.white,
                          ),
                          Align(
                            alignment: const Alignment(-1, 0.5),
                            child: floatingIcon(Icons.smartphone),
                          ),
                          Align(
                            alignment: const Alignment(1, -0.6),
                            child: floatingIcon(Icons.headphones),
                          ),
                          Align(
                            alignment: const Alignment(0.75, 0.95),
                            child: floatingIcon(Icons.watch),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      "Next-gen electronics, delivered.",
                      style: TextStyle(color: sky, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            // ---------- White form sheet ----------
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: screenHeight - bannerHeight,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? "Welcome Back" : "Welcome $name",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: navy,
                            fontFamily: GoogleFonts.lato().fontFamily,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Sign in to continue shopping the latest tech.",
                          style: TextStyle(color: greyText),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: fieldDecoration(
                            hint: "Enter your email",
                            label: "Email",
                            icon: Icons.person_outline,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email cannot be empty';
                            }
                            if (!value.contains('@')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            name = value;
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: hidePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => moveToHome(context),
                          decoration: fieldDecoration(
                            hint: "Enter password",
                            label: "Password",
                            icon: Icons.lock_outline,
                            suffix: IconButton(
                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: greyText,
                              ),
                              onPressed: () {
                                setState(() {
                                  hidePassword = !hidePassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password cannot be empty';
                            } else if (value.length < 6) {
                              return 'Password must be at least 6 characters long';
                            }
                            return null;
                          },
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => forgotPassword(context),
                            child: const Text("Forgot Password?"),
                          ),
                        ),
                        const SizedBox(height: 4),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return Center(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  changeButton ? 28 : 16,
                                ),
                                onTap: changeButton
                                    ? null
                                    : () => moveToHome(context),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                  width: changeButton
                                      ? 56
                                      : constraints.maxWidth,
                                  height: 56,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: blue,
                                    borderRadius: BorderRadius.circular(
                                      changeButton ? 28 : 16,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: blue.withValues(alpha: 0.35),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: changeButton
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          "Login",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 22),
                        const Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                "or continue with",
                                style: TextStyle(color: greyText, fontSize: 12),
                              ),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Google Sign-In button
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: navy,
                              side: const BorderSide(color: Color(0xFFD0D5DD)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: isGoogleLoading
                                ? null
                                : signInWithGoogle,
                            icon: isGoogleLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "G",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: blue,
                                    ),
                                  ),
                            label: const Text("Continue with Google"),
                          ),
                        ),
                        const SizedBox(height: 22),
                        // Sign Up link -> Register page
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don't have an account?"),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                MyRoutes.registerRoute,
                              ),
                              child: const Text(
                                "Sign Up",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Small round icon used in the banner illustration.
  Widget floatingIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.12),
      ),
      child: Icon(icon, color: sky, size: 26),
    );
  }
}
