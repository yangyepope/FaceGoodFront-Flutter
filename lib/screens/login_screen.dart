import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/animated_face_logo.dart';

enum LoginView { main, phoneInput, otpInput, appleAuthorize }

/// Login Screen replicating the React LoginModal
/// Features: One-click Login, Phone Input (SMS), OTP Input, Apple Login Simulation
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  LoginView _view = LoginView.main;
  bool _agreed = false;
  bool _loading = false;
  bool _showError = false;
  String _errorMsg = '请先阅读并同意服务条款';
  
  // Phone & OTP
  String _phoneNumber = '';
  String _otpCode = '';
  int _countdown = 60;
  Timer? _timer;

  // Apple Auth
  bool _isFaceIdScanning = false;

  // Animations
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 500)
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 10.0)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);
        
    _shakeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _shakeController.reset();
      }
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _triggerError([String? msg]) {
    setState(() {
      _errorMsg = msg ?? '请先阅读并同意服务条款';
      _showError = true;
    });
    _shakeController.forward();
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showError = false;
        });
      }
    });
  }

  // --- Actions ---

  void _handleOneClickLogin() {
    if (!_agreed) {
      _triggerError();
      return;
    }
    
    setState(() => _loading = true);
    // Simulate login
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _loading = false);
        Navigator.of(context).pop(true);
      }
    });
  }

  void _handleSocialLogin(String type) {
    if (type == 'sms') {
      // Phone login bypasses the main agreement check
      setState(() => _view = LoginView.phoneInput);
      return;
    }

    if (!_agreed) {
      _triggerError();
      return;
    }

    if (type == 'apple') {
      setState(() => _view = LoginView.appleAuthorize);
      return;
    }

    setState(() => _loading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _loading = false);
        if (type == 'sms') {
          setState(() => _view = LoginView.phoneInput);
        } else {
          // WeChat or others
          Navigator.of(context).pop(true);
        }
      }
    });
  }

  void _handleGetCode() {
    if (_phoneNumber.length != 11) return;
    
    setState(() => _loading = true);
    // Simulate SMS API
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _loading = false;
          _view = LoginView.otpInput;
          _otpCode = '';
          _countdown = 60;
        });
        _startTimer();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  void _handleVerifyOtp() {
    setState(() => _loading = true);
    // Simulate Verification
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _loading = false);
        Navigator.of(context).pop(true);
      }
    });
  }

  void _handleAppleConfirm() {
    setState(() => _isFaceIdScanning = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isFaceIdScanning = false);
        Navigator.of(context).pop(true);
      }
    });
  }

  void _handleAppleCancel() {
    setState(() => _view = LoginView.main);
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _triggerError('授权失败');
    });
  }

  // --- Keypad Logic ---
  void _handleKeyPress(String key) {
    if (_loading) return;

    if (_view == LoginView.phoneInput) {
      if (key == 'backspace') {
        if (_phoneNumber.isNotEmpty) {
          setState(() => _phoneNumber = _phoneNumber.substring(0, _phoneNumber.length - 1));
        }
      } else if (_phoneNumber.length < 11) {
        setState(() => _phoneNumber += key);
      }
    } else if (_view == LoginView.otpInput) {
      if (key == 'backspace') {
        if (_otpCode.isNotEmpty) {
          setState(() => _otpCode = _otpCode.substring(0, _otpCode.length - 1));
        }
      } else if (_otpCode.length < 4) {
        setState(() {
          _otpCode += key;
          if (_otpCode.length == 4) {
            _handleVerifyOtp();
          }
        });
      }
    }
  }

  // --- Renderers ---

  Widget _renderMainView() {
    return Column(
      children: [
        const SizedBox(height: 80),
        // Logo
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFD946EF), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD946EF).withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const AnimatedFaceLogo(size: 40, color: Colors.white),
        ),
        
        const SizedBox(height: 60),
        
        // Masked Phone Number
        const Text(
          "130****8699",
          style: TextStyle(
            color: Colors.white, 
            fontSize: 28, 
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "中国电信提供认证服务",
          style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12),
        ),
        
        const SizedBox(height: 40),
        
        // One-Click Login Button
        GestureDetector(
          onTap: _loading ? null : _handleOneClickLogin,
          child: Container(
            width: double.infinity,
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEC4899).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: _loading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text(
                      "本机号码一键登录",
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Agreement
        AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_shakeAnimation.value, 0),
              child: child,
            );
          },
          child: GestureDetector(
            onTap: () {
              setState(() => _agreed = !_agreed);
              if (_agreed) setState(() => _showError = false);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      _agreed ? LucideIcons.checkCircle2 : LucideIcons.circle,
                      color: _agreed ? Colors.white : (_showError ? Colors.red : Colors.white.withValues(alpha: 0.3)),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: "同意 ",
                        style: TextStyle(color: _showError ? Colors.red : Colors.white.withValues(alpha: 0.5), fontSize: 11, height: 1.4),
                        children: const [
                          TextSpan(
                            text: "《中国电信天翼账号服务条款》",
                            style: TextStyle(decoration: TextDecoration.underline),
                          ),
                          TextSpan(
                            text: "《用户协议》",
                            style: TextStyle(decoration: TextDecoration.underline),
                          ),
                          TextSpan(
                            text: "《隐私政策》",
                            style: TextStyle(decoration: TextDecoration.underline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        const Spacer(),
        
        // Other Login Methods Divider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            children: [
              Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "其他方式登录",
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12),
                ),
              ),
              Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Social Logins
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // WeChat
            _buildSocialBtnContainer(
              onTap: () => _handleSocialLogin('wechat'),
              child: SvgPicture.string(
                '''<svg viewBox="0 0 24 24"><path d="M8 2.5c-4.4 0-8 3.1-8 7 0 2.3 1.3 4.3 3.3 5.5l-0.8 2.8 3.3-1.6c0.6 0.1 1.2 0.2 1.8 0.2 0.2 0 0.5 0 0.7 0-0.1-0.4-0.1-0.8-0.1-1.2 0-3.6 3.1-6.6 7-6.6 0.2 0 0.5 0 0.7 0-1-3.6-4.1-6.1-7.9-6.1zM5.5 8c-0.6 0-1-0.4-1-1s0.4-1 1-1 1 0.4 1 1-0.4 1-1 1zM10.5 8c-0.6 0-1-0.4-1-1s0.4-1 1-1 1 0.4 1 1-0.4 1-1 1zM17.5 10.5c-3.3 0-6 2.5-6 5.5 0 1.7 0.9 3.2 2.3 4.2l-0.8 2.3 2.8-1.4c0.5 0.1 1.1 0.2 1.6 0.2 3.3 0 6-2.5 6-5.5s-2.7-5.5-6-5.5zM16 14.5c-0.4 0-0.8-0.3-0.8-0.8s0.3-0.8 0.8-0.8 0.8 0.3 0.8 0.8-0.3 0.8-0.8 0.8zM20 14.5c-0.4 0-0.8-0.3-0.8-0.8s0.3-0.8 0.8-0.8 0.8 0.3 0.8 0.8-0.3 0.8-0.8 0.8z"/></svg>''',
                width: 28, height: 28,
                colorFilter: const ColorFilter.mode(Color(0xFF07C160), BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 32),
            
            // Phone (SMS)
            _buildSocialBtnContainer(
              onTap: () => _handleSocialLogin('sms'),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.smartphone, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 32),
            
            // Apple
            _buildSocialBtnContainer(
              onTap: () => _handleSocialLogin('apple'),
              child: SvgPicture.string(
                '''<svg viewBox="0 0 24 24"><path d="M18.71,19.5c-1.03,1.17-2.11,2.33-3.73,2.38c-1.62,0.04-2.13-0.95-3.99-0.95c-1.87,0-2.45,0.92-3.96,0.97 c-1.59,0.05-2.8-1.59-3.8-3.04C1.13,15.86,0.36,12.98,1.4,11.18c1.03-1.78,2.88-2.9,4.88-2.94c1.58-0.03,3.08,1.06,4.04,1.06 c0.96,0,2.75-1.31,4.64-1.12c0.79,0.03,3.01,0.32,4.43,2.4c-0.11,0.07-2.65,1.54-2.62,4.59C16.8,17.65,17.98,18.96,18.71,19.5z M13,3.5c0.85-1.03,1.43-2.46,1.27-3.89c-1.23,0.05-2.72,0.82-3.6,1.85c-0.79,0.9-1.48,2.34-1.29,3.72 C10.74,5.26,12.16,4.52,13,3.5z"/></svg>''',
                width: 24, height: 24,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSocialBtnContainer({required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  Widget _renderPhoneInputView() {
    return Column(
      children: [
        // Header
        Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
              onPressed: () => setState(() => _view = LoginView.main),
            ),
            const Spacer(),
          ],
        ),
        
        const SizedBox(height: 20),
        
        // Logo (Centered)
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFD946EF), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD946EF).withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const AnimatedFaceLogo(size: 40, color: Colors.white),
        ),
        
        const SizedBox(height: 40),
        
        // Input Area
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "请输入手机号",
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                height: 40,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFD946EF), width: 2)),
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      _phoneNumber,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                    // Blinking Cursor
                    const _BlinkingCursor(),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Get Code Button
        GestureDetector(
          onTap: _phoneNumber.length == 11 ? _handleGetCode : null,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            height: 50,
            decoration: BoxDecoration(
              color: _phoneNumber.length == 11 ? const Color(0xFFD946EF) : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: _loading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(
                    "获取验证码",
                    style: TextStyle(
                      color: _phoneNumber.length == 11 ? Colors.white : Colors.white.withValues(alpha: 0.3),
                      fontSize: 16,
                      fontWeight: FontWeight.bold
                    ),
                  ),
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Agreement
        GestureDetector(
          onTap: () => setState(() => _agreed = !_agreed),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _agreed ? LucideIcons.checkCircle2 : LucideIcons.circle,
                color: _agreed ? const Color(0xFFD946EF) : Colors.white.withValues(alpha: 0.3),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text.rich(
                TextSpan(
                  text: "同意 ",
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                  children: const [
                    TextSpan(
                      text: "《用户协议》",
                      style: TextStyle(decoration: TextDecoration.underline),
                    ),
                    TextSpan(text: " "),
                    TextSpan(
                      text: "《隐私政策》",
                      style: TextStyle(decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const Spacer(),
        
        // Keypad
        _renderKeypad(),
      ],
    );
  }

  // --- Renderers ---
  
  Widget _renderKeypad() {
    return Container(
      color: const Color(0xFF1E293B), // Dark background for keypad
      padding: const EdgeInsets.only(top: 10, bottom: 30),
      child: Column(
        children: [
          Row(children: [_buildKey('1'), _buildKey('2'), _buildKey('3')]),
          Row(children: [_buildKey('4'), _buildKey('5'), _buildKey('6')]),
          Row(children: [_buildKey('7'), _buildKey('8'), _buildKey('9')]),
          Row(children: [
            Expanded(child: Container(height: 60, color: Colors.transparent)), // Empty
            _buildKey('0'), 
            _buildKey('backspace', icon: LucideIcons.delete)
          ]),
        ],
      ),
    );
  }

  Widget _buildKey(String value, {IconData? icon}) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _handleKeyPress(value),
        behavior: HitTestBehavior.translucent,
        child: Container(
          height: 60,
          alignment: Alignment.center,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: icon != null 
            ? Icon(icon, color: Colors.white, size: 24)
            : Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
              ),
        ),
      ),
    );
  }

  Widget _renderOtpInputView() {
    return Column(
      children: [
        // Header
        Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
              onPressed: () => setState(() => _view = LoginView.phoneInput),
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          "输入验证码",
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "已发送至 +86 $_phoneNumber",
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
        ),
        
        const SizedBox(height: 40),
        
        // Code Display
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            bool hasValue = index < _otpCode.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 50, height: 60,
              decoration: BoxDecoration(
                color: hasValue ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
                border: Border.all(color: hasValue ? const Color(0xFFEC4899) : Colors.white.withValues(alpha: 0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  hasValue ? _otpCode[index] : "",
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ),
        
        const SizedBox(height: 20),
        
        // Resend Timer
        Text(
          _countdown > 0 ? "${_countdown}s 后重新发送" : "重新发送",
          style: TextStyle(
            color: _countdown > 0 ? Colors.white.withValues(alpha: 0.3) : const Color(0xFFEC4899),
            fontSize: 14,
          ),
        ),

        const Spacer(),
        _renderKeypad(),
      ],
    );
  }

  Widget _renderAppleAuthorizeView() {
    return Container(
      color: const Color(0xFF1C1C1E),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 48, height: 48,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Center(child: Icon(Icons.apple, size: 28, color: Colors.black)),
                ),
                const SizedBox(height: 16),
                const Text(
                  "使用 Apple ID 登录",
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("App ", style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
                    const Text("FaceGood", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          
          // Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("名称", style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
                    const Text("FaceGood User", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Divider(color: Colors.white24, height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("邮件", style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
                    const Text("隐藏邮件地址", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                if (_isFaceIdScanning)
                  const Column(
                    children: [
                      Icon(LucideIcons.scanFace, color: Colors.blue, size: 48),
                      SizedBox(height: 16),
                      Text("Face ID", style: TextStyle(color: Colors.white)),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _handleAppleConfirm,
                      child: const Text("继续", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                
                const SizedBox(height: 16),
                
                if (!_isFaceIdScanning)
                  GestureDetector(
                    onTap: _handleAppleCancel,
                    child: const Text("取消", style: TextStyle(color: Colors.blue, fontSize: 16)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Close Button (Only show if not in Apple view)
          if (_view != LoginView.appleAuthorize)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16,
              child: IconButton(
                icon: const Icon(LucideIcons.x, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),

          // Help Button (Only show if not in Apple view)
          if (_view != LoginView.appleAuthorize)
            Positioned(
              top: MediaQuery.of(context).padding.top + 22,
              right: 16,
              child: Text(
                "帮助",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),
            ),
            
          // Error Toast
          if (_showError)
            Positioned(
              top: MediaQuery.of(context).padding.top + 60,
              left: 0, right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.alertCircle, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(_errorMsg, style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),

          // Main Content with Transition
          Padding(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 40),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: KeyedSubtree(
                key: ValueKey(_view),
                child: _view == LoginView.main 
                    ? _renderMainView()
                    : _view == LoginView.phoneInput
                        ? _renderPhoneInputView()
                        : _view == LoginView.otpInput
                            ? _renderOtpInputView()
                            : _renderAppleAuthorizeView(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor();
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2, height: 24,
        color: const Color(0xFFD946EF),
      ),
    );
  }
}
