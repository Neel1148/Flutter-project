// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/utils/routes.dart';
// import 'package:google_fonts/google_fonts.dart';

// class RegisterPage extends StatefulWidget {
//   const RegisterPage({super.key});

//   @override
//   State<RegisterPage> createState() => _RegisterPageState();
// }

// class _RegisterPageState extends State<RegisterPage> {
//   // Same brand colors as the login page
//   static const Color navy = Color(0xFF101828);
//   static const Color blue = Color(0xFF2563EB);
//   static const Color sky = Color(0xFF38BDF8);
//   static const Color greyText = Color(0xFF667085);

//   final _formKey = GlobalKey<FormState>();
//   final _passwordController = TextEditingController();

//   bool changeButton = false;
//   bool hidePassword = true;
//   bool hideConfirm = true;
//   bool acceptTerms = false;
//   bool showTermsError = false;

//   @override
//   void dispose() {
//     _passwordController.dispose();
//     super.dispose();
//   }

//   Future<void> createAccount(BuildContext context) async {
//     final formOk = _formKey.currentState!.validate();
//     setState(() {
//       showTermsError = !acceptTerms;
//     });
//     if (!formOk || !acceptTerms) return;

//     FocusScope.of(context).unfocus();
//     setState(() {
//       changeButton = true;
//     });
//     await Future.delayed(const Duration(seconds: 1));

//     if (!context.mounted) return;
//     // Go to Home and remove Login/Register from the back stack.
//     await Navigator.pushNamedAndRemoveUntil(
//       context,
//       MyRoutes.homeRoute,
//       (route) => false,
//     );
//   }

//   // Same rounded look as the login page fields.
//   InputDecoration fieldDecoration({
//     required String hint,
//     required String label,
//     required IconData icon,
//     Widget? suffix,
//   }) {
//     return InputDecoration(
//       hintText: hint,
//       labelText: label,
//       counterText: "",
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
//     final bannerHeight = (screenHeight * 0.24).clamp(180.0, 240.0);

//     return Material(
//       color: navy,
//       child: SingleChildScrollView(
//         child: Column(
//           children: [
//             // ---------- Top banner ----------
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
//                 child: Stack(
//                   children: [
//                     // Back button -> Login page
//                     Positioned(
//                       left: 8,
//                       top: 4,
//                       child: IconButton(
//                         onPressed: () => Navigator.pop(context),
//                         icon: const Icon(Icons.arrow_back, color: Colors.white),
//                       ),
//                     ),
//                     Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: blue,
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: const Icon(
//                                   Icons.bolt,
//                                   color: Colors.white,
//                                   size: 26,
//                                 ),
//                               ),
//                               const SizedBox(width: 10),
//                               Text(
//                                 "TechNova",
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 28,
//                                   fontWeight: FontWeight.w800,
//                                   fontFamily: GoogleFonts.lato().fontFamily,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 18),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               for (final icon in const [
//                                 Icons.smartphone,
//                                 Icons.laptop_mac,
//                                 Icons.headphones,
//                                 Icons.watch,
//                               ])
//                                 Container(
//                                   margin: const EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                   ),
//                                   padding: const EdgeInsets.all(10),
//                                   decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: Colors.white.withValues(alpha: 0.12),
//                                   ),
//                                   child: Icon(icon, color: sky, size: 24),
//                                 ),
//                             ],
//                           ),
//                         ],
//                       ),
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
//                         Text(
//                           "Create Account",
//                           style: TextStyle(
//                             fontSize: 26,
//                             fontWeight: FontWeight.bold,
//                             color: navy,
//                             fontFamily: GoogleFonts.lato().fontFamily,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         const Text(
//                           "Join TechNova and start shopping the latest tech.",
//                           style: TextStyle(color: greyText),
//                         ),
//                         const SizedBox(height: 24),
//                         // Full name
//                         TextFormField(
//                           textInputAction: TextInputAction.next,
//                           textCapitalization: TextCapitalization.words,
//                           decoration: fieldDecoration(
//                             hint: "Enter your full name",
//                             label: "Full Name",
//                             icon: Icons.person_outline,
//                           ),
//                           validator: (value) {
//                             if (value == null || value.trim().isEmpty) {
//                               return 'Full name cannot be empty';
//                             } else if (value.trim().length < 3) {
//                               return 'Name is too short';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         // Email
//                         TextFormField(
//                           keyboardType: TextInputType.emailAddress,
//                           textInputAction: TextInputAction.next,
//                           decoration: fieldDecoration(
//                             hint: "Enter your email",
//                             label: "Email",
//                             icon: Icons.email_outlined,
//                           ),
//                           validator: (value) {
//                             if (value == null || value.trim().isEmpty) {
//                               return 'Email cannot be empty';
//                             }
//                             final emailRegex = RegExp(
//                               r'^[\w.+-]+@[\w-]+\.[\w.-]+$',
//                             );
//                             if (!emailRegex.hasMatch(value.trim())) {
//                               return 'Enter a valid email address';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         // Mobile number
//                         TextFormField(
//                           keyboardType: TextInputType.phone,
//                           textInputAction: TextInputAction.next,
//                           maxLength: 10,
//                           decoration: fieldDecoration(
//                             hint: "10-digit mobile number",
//                             label: "Mobile Number",
//                             icon: Icons.phone_outlined,
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Mobile number cannot be empty';
//                             }
//                             if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
//                               return 'Enter a valid 10-digit mobile number';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         // Password
//                         TextFormField(
//                           controller: _passwordController,
//                           obscureText: hidePassword,
//                           textInputAction: TextInputAction.next,
//                           decoration: fieldDecoration(
//                             hint: "Create a password",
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
//                         const SizedBox(height: 16),
//                         // Confirm password
//                         TextFormField(
//                           obscureText: hideConfirm,
//                           textInputAction: TextInputAction.done,
//                           decoration: fieldDecoration(
//                             hint: "Re-enter your password",
//                             label: "Confirm Password",
//                             icon: Icons.lock_reset_outlined,
//                             suffix: IconButton(
//                               icon: Icon(
//                                 hideConfirm
//                                     ? Icons.visibility_off_outlined
//                                     : Icons.visibility_outlined,
//                                 color: greyText,
//                               ),
//                               onPressed: () {
//                                 setState(() {
//                                   hideConfirm = !hideConfirm;
//                                 });
//                               },
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please confirm your password';
//                             } else if (value != _passwordController.text) {
//                               return 'Passwords do not match';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 12),
//                         // Terms and conditions
//                         Row(
//                           children: [
//                             Checkbox(
//                               value: acceptTerms,
//                               activeColor: blue,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(5),
//                               ),
//                               onChanged: (value) {
//                                 setState(() {
//                                   acceptTerms = value ?? false;
//                                   if (acceptTerms) showTermsError = false;
//                                 });
//                               },
//                             ),
//                             const Expanded(
//                               child: Text(
//                                 "I agree to the Terms & Conditions and Privacy Policy",
//                                 style: TextStyle(fontSize: 13),
//                               ),
//                             ),
//                           ],
//                         ),
//                         if (showTermsError)
//                           const Padding(
//                             padding: EdgeInsets.only(left: 12, bottom: 4),
//                             child: Text(
//                               "Please accept the terms to continue",
//                               style: TextStyle(
//                                 color: Colors.redAccent,
//                                 fontSize: 12,
//                               ),
//                             ),
//                           ),
//                         const SizedBox(height: 12),
//                         // Create Account button (same style as Login button)
//                         LayoutBuilder(
//                           builder: (context, constraints) {
//                             return Center(
//                               child: InkWell(
//                                 borderRadius: BorderRadius.circular(
//                                   changeButton ? 28 : 16,
//                                 ),
//                                 onTap: changeButton
//                                     ? null
//                                     : () => createAccount(context),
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
//                                           "Create Account",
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
//                         const SizedBox(height: 14),
//                         // Back to Login
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Text("Already have an account?"),
//                             TextButton(
//                               onPressed: () => Navigator.pop(context),
//                               child: const Text(
//                                 "Login",
//                                 style: TextStyle(fontWeight: FontWeight.w700),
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
// }
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Same brand colors as the login page
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color sky = Color(0xFF38BDF8);
  static const Color greyText = Color(0xFF667085);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool changeButton = false;
  bool hidePassword = true;
  bool hideConfirm = true;
  bool acceptTerms = false;
  bool showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Saves the new user in MariaDB (through the API), then opens Home.
  Future<void> createAccount(BuildContext context) async {
    final formOk = _formKey.currentState!.validate();
    setState(() {
      showTermsError = !acceptTerms;
    });
    if (!formOk || !acceptTerms) return;

    FocusScope.of(context).unfocus();
    setState(() {
      changeButton = true;
    });

    try {
      await ApiService.instance.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      setState(() {
        changeButton = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account created. Welcome to TechNova!")),
    );
    // Go to Home and remove Login/Register from the back stack.
    await Navigator.pushNamedAndRemoveUntil(
      context,
      MyRoutes.homeRoute,
      (route) => false,
    );
  }

  // Same rounded look as the login page fields.
  InputDecoration fieldDecoration({
    required String hint,
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      counterText: "",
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
    final bannerHeight = (screenHeight * 0.24).clamp(180.0, 240.0);

    return Scaffold(
      backgroundColor: navy,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------- Top banner ----------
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
                child: Stack(
                  children: [
                    // Back button -> Login page
                    Positioned(
                      left: 8,
                      top: 4,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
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
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final icon in const [
                                Icons.smartphone,
                                Icons.laptop_mac,
                                Icons.headphones,
                                Icons.watch,
                              ])
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.12),
                                  ),
                                  child: Icon(icon, color: sky, size: 24),
                                ),
                            ],
                          ),
                        ],
                      ),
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
                          "Create Account",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: navy,
                            fontFamily: GoogleFonts.lato().fontFamily,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Join TechNova and start shopping the latest tech.",
                          style: TextStyle(color: greyText),
                        ),
                        const SizedBox(height: 24),
                        // Full name
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: fieldDecoration(
                            hint: "Enter your full name",
                            label: "Full Name",
                            icon: Icons.person_outline,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Full name cannot be empty';
                            } else if (value.trim().length < 3) {
                              return 'Name is too short';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: fieldDecoration(
                            hint: "Enter your email",
                            label: "Email",
                            icon: Icons.email_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email cannot be empty';
                            }
                            final emailRegex = RegExp(
                              r'^[\w.+-]+@[\w-]+\.[\w.-]+$',
                            );
                            if (!emailRegex.hasMatch(value.trim())) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Mobile number
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          maxLength: 10,
                          decoration: fieldDecoration(
                            hint: "10-digit mobile number",
                            label: "Mobile Number",
                            icon: Icons.phone_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Mobile number cannot be empty';
                            }
                            if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
                              return 'Enter a valid 10-digit mobile number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Password
                        TextFormField(
                          controller: _passwordController,
                          obscureText: hidePassword,
                          textInputAction: TextInputAction.next,
                          decoration: fieldDecoration(
                            hint: "Create a password",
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
                        const SizedBox(height: 16),
                        // Confirm password
                        TextFormField(
                          obscureText: hideConfirm,
                          textInputAction: TextInputAction.done,
                          decoration: fieldDecoration(
                            hint: "Re-enter your password",
                            label: "Confirm Password",
                            icon: Icons.lock_reset_outlined,
                            suffix: IconButton(
                              icon: Icon(
                                hideConfirm
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: greyText,
                              ),
                              onPressed: () {
                                setState(() {
                                  hideConfirm = !hideConfirm;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            } else if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        // Terms and conditions
                        Row(
                          children: [
                            Checkbox(
                              value: acceptTerms,
                              activeColor: blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  acceptTerms = value ?? false;
                                  if (acceptTerms) showTermsError = false;
                                });
                              },
                            ),
                            const Expanded(
                              child: Text(
                                "I agree to the Terms & Conditions and Privacy Policy",
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        if (showTermsError)
                          const Padding(
                            padding: EdgeInsets.only(left: 12, bottom: 4),
                            child: Text(
                              "Please accept the terms to continue",
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        // Create Account button (same style as Login button)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return Center(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  changeButton ? 28 : 16,
                                ),
                                onTap: changeButton
                                    ? null
                                    : () => createAccount(context),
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
                                          "Create Account",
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
                        const SizedBox(height: 14),
                        // Back to Login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account?"),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                "Login",
                                style: TextStyle(fontWeight: FontWeight.w700),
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
}
