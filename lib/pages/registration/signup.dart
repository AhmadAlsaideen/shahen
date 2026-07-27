import 'package:flutter/material.dart';
import 'package:shahen/main.dart';
import 'package:shahen/services/authentication.dart'; // Import AuthService

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  
  String _selectedAccountType = 'shipper'; // Default to 'shipper'
  final AuthService _authService = AuthService();  // Instance of AuthService

  // Sign-up method
  void signup() async {
    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final phone = _phoneController.text.trim();

    // Validate input
    String? validationMessage = _validateInput(fullName, email, password, confirmPassword, phone);
    if (validationMessage != null) {
      _showSnackbar(validationMessage);
      return;
    }

    // Firebase sign-up logic
    try {
      var user = await _authService.signUp(email, password);
      if (user != null) 
      {
        _showSnackbar(isArabicNotifier.value ? 'تم إنشاء الحساب بنجاح!' : 'Account created successfully!');

        // Navigate to ShipperSignupPage or DriverSignupPage depending on account type
        Navigator.pushReplacementNamed(
          context,
          _selectedAccountType == 'shipper' ? '/shipper_signup' : '/driver_signup',
          arguments: {
            'fullName': fullName,
            'email': email,
            'password': password,
            'phone': phone,
          },
        );
      } else {
        _showSnackbar(isArabicNotifier.value ? 'فشل في إنشاء الحساب' : 'Sign-up failed');
      }
    } catch (e) {
      _showSnackbar(isArabicNotifier.value ? 'حدث خطأ، حاول مجددًا' : 'An error occurred, please try again');
    }
  }

  // Validation method to reduce redundancy
  String? _validateInput(String fullName, String email, String password, String confirmPassword, String phone) {
    if (fullName.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty || phone.isEmpty) {
      return isArabicNotifier.value ? 'يرجى ملء جميع الحقول' : 'Please fill all fields';
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return isArabicNotifier.value ? 'البريد الإلكتروني غير صالح' : 'Invalid email format';
    }

    if (password.length < 6) {
      return isArabicNotifier.value ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : 'Password must be at least 6 characters';
    }

    if (password != confirmPassword) {
      return isArabicNotifier.value ? 'كلمات المرور غير متطابقتين' : 'Passwords do not match';
    }

    if (!RegExp(r'^\+?[\d\s-]{10,15}$').hasMatch(phone)) {
      return isArabicNotifier.value ? 'رقم الهاتف غير صالح' : 'Invalid phone number';
    }

    return null;
  }

  // Show snack bar messages
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                isArabic ? 'إنشاء حساب' : 'Sign Up',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w300,
                ),
              ),
              centerTitle: true,
              backgroundColor: const Color.fromARGB(255, 2, 36, 68),
              actions: [
                IconButton(
                  icon: const Icon(Icons.language, color: Color.fromARGB(255, 212, 175, 55)),
                  onPressed: () => isArabicNotifier.value = !isArabicNotifier.value,
                  tooltip: isArabic ? 'English' : 'العربية',
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLogo(),
                      _buildHeaderText(isArabic),
                      const SizedBox(height: 40.0),
                      _buildTextField(_fullNameController, isArabic ? 'الاسم الكامل' : 'Full Name', TextInputType.name),
                      const SizedBox(height: 20.0),
                      _buildTextField(_emailController, isArabic ? 'البريد الإلكتروني' : 'Email', TextInputType.emailAddress),
                      const SizedBox(height: 20.0),
                      _buildTextField(_passwordController, isArabic ? 'كلمة المرور' : 'Password', TextInputType.visiblePassword, obscureText: true),
                      const SizedBox(height: 20.0),
                      _buildTextField(_confirmPasswordController, isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password', TextInputType.visiblePassword, obscureText: true),
                      const SizedBox(height: 20.0),
                      _buildTextField(_phoneController, isArabic ? 'رقم الهاتف' : 'Phone Number', TextInputType.phone),
                      const SizedBox(height: 20.0),
                      _buildAccountTypeDropdown(isArabic),
                      const SizedBox(height: 40.0),
                      _buildContinueButton(isArabic),
                      const SizedBox(height: 20.0),
                      _buildLoginLink(isArabic),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Build logo widget
  Widget _buildLogo() {
    return Container(
      margin: const EdgeInsets.only(top: 20.0, bottom: 20.0),
      child: Image.asset(
        'assets/pictures/banner.PNG',
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  // Build header text widget
  Widget _buildHeaderText(bool isArabic) {
    return Text(
      isArabic ? 'مرحبًا! أنشئ حسابك الآن' : 'Welcome! Create your account',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color.fromARGB(255, 2, 36, 68),
      ),
      textAlign: TextAlign.center,
    );
  }

  // Build generic TextField widget
  Widget _buildTextField(TextEditingController controller, String labelText, TextInputType keyboardType, {bool obscureText = false}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color.fromARGB(255, 212, 175, 55)),
          borderRadius: BorderRadius.circular(10.0),
        ),
        labelStyle: TextStyle(color: Color.fromARGB(255, 2, 36, 68)),
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      textDirection: isArabicNotifier.value ? TextDirection.rtl : TextDirection.ltr,
    );
  }

  // Account Type dropdown
  Widget _buildAccountTypeDropdown(bool isArabic) {
    return DropdownButton<String>(
      value: _selectedAccountType,
      items: [
        DropdownMenuItem(
          value: 'shipper',
          child: Text(isArabic ? 'شاحن' : 'Shipper'),
        ),
        DropdownMenuItem(
          value: 'driver',
          child: Text(isArabic ? 'سائق' : 'Driver'),
        ),
      ],
      onChanged: (String? newValue) {
        setState(() {
          _selectedAccountType = newValue!;
        });
      },
      hint: Text(
        isArabic ? 'نوع الحساب' : 'Account Type',
        style: TextStyle(color: Color.fromARGB(255, 2, 36, 68)),
      ),
      isExpanded: true, // Makes the dropdown fill available width
    );
  }

  // Continue button
  Widget _buildContinueButton(bool isArabic) {
    return ElevatedButton(
      onPressed: signup,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(200, 50),
        backgroundColor: Color.fromARGB(255, 212, 175, 55),
        foregroundColor: Color.fromARGB(255, 2, 36, 68),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      child: Text(
        isArabic ? 'أكمل' : 'Continue',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  // Login link
  Widget _buildLoginLink(bool isArabic) {
    return TextButton(
      onPressed: () {
        Navigator.pushReplacementNamed(context, '/login');
      },
      child: Text(
        isArabic ? 'هل لديك حساب؟ سجل الدخول' : "Already have an account? Log in",
        style: TextStyle(
          color: Color.fromARGB(255, 212, 175, 55),
          fontSize: 14,
          decoration: TextDecoration.underline,
        ),
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      ),
    );
  }
}
