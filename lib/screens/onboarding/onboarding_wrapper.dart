import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../dashboard/main_dashboard.dart';

class OnboardingWrapper extends StatefulWidget {
  const OnboardingWrapper({super.key});

  @override
  State<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends State<OnboardingWrapper> {
  int _currentStep = 0;
  bool _termsAccepted = false;
  String? _userType;
  String? _sexuality;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkExistingProfile();
  }

  Future<void> _checkExistingProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data()?['onboarding_completed'] == true) {
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainDashboard()));
        }
        return;
      }
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfileAndComplete() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'user_type': _userType,
        'sexuality': _sexuality,
        'quiz_answers': _quizAnswers,
        'onboarding_completed': true,
        'updated_at': FieldValue.serverTimestamp(),
        'email': user.email,
      }, SetOptions(merge: true));
      
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainDashboard()));
      }
    }
  }
  
  final List<String> _quizQuestions = [
    "I'm open to trying new things in the bedroom.",
    "Communication is the key to our intimacy.",
    "I want to explore more romantic gestures.",
    "Spontaneity is important to me.",
  ];
  final Map<String, String> _quizAnswers = {};

  void _nextStep() {
    setState(() {
      _currentStep++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0C1D),
        body: Center(child: CircularProgressIndicator(color: Colors.pinkAccent)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0C1D),
      body: Stack(
        children: [
          // Global Animated Background Blobs
          _buildAnimatedBackground(),
          
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.2, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: _buildCurrentStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return Stack(
      children: [
        Positioned(
          top: -50,
          left: -50,
          child: _buildBlurBlob(300, Colors.pinkAccent.withOpacity(0.1)),
        ),
        Positioned(
          bottom: -50,
          right: -50,
          child: _buildBlurBlob(400, Colors.purpleAccent.withOpacity(0.1)),
        ),
      ],
    );
  }

  Widget _buildBlurBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0: return _buildStep0Intro();
      case 1: return _buildStep1Terms();
      case 2: return _buildStep2Experience();
      case 3: return _buildStep3Profile();
      case 4: return _buildStep4QuizStart();
      case 5: return _buildStep5QuizQuestions();
      case 6: return _buildStep6Result();
      default: return _buildStep0Intro();
    }
  }

  Widget _buildStep0Intro() {
    return Container(
      key: const ValueKey(0),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 80, color: Colors.pinkAccent),
          const SizedBox(height: 30),
          DefaultTextStyle(
            style: const TextStyle(
              fontSize: 36, 
              fontWeight: FontWeight.bold, 
              color: Colors.white,
              letterSpacing: 2,
            ),
            child: AnimatedTextKit(
              animatedTexts: [
                WavyAnimatedText('SCRATCH'),
                WavyAnimatedText('ADVENTURE'),
              ],
              isRepeatingAnimation: true,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            "Sensual Discovery & Intimate Fun", 
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
          const SizedBox(height: 100),
          _buildPrimaryButton("GET STARTED", _nextStep),
        ],
      ),
    );
  }

  Widget _buildStep1Terms() {
    return Container(
      key: const ValueKey(1),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.verified_user_rounded, color: Colors.blueAccent, size: 60),
          const SizedBox(height: 20),
          const Text(
            "Safety & Privacy", 
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 30),
          const Expanded(
            child: SingleChildScrollView(
              child: Text(
                "Read and accept our terms and conditions, privacy policies, and disclaimer.\n\nWe ensure that your data is encrypted and your privacy is our top priority. By proceeding, you confirm that you are over 18 and consent to the experience.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 15, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => setState(() => _termsAccepted = !_termsAccepted),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Checkbox(
                  value: _termsAccepted,
                  onChanged: (val) => setState(() => _termsAccepted = val!),
                  activeColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
                const Text("I accept all policies", style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildPrimaryButton("CONTINUE", _nextStep, isEnabled: _termsAccepted),
        ],
      ),
    );
  }

  Widget _buildStep2Experience() {
    return Container(
      key: const ValueKey(2),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Experience Like Never Before", 
            textAlign: TextAlign.center, 
            style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 40),
          const Text(
            "Scratch Adventure will guide you through a world with no bounds. Every touch, every kiss, and every intimate encounter will leave you breathless and craving for more.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 80),
          _buildPrimaryButton("LET'S GO", _nextStep),
        ],
      ),
    );
  }

  Widget _buildStep3Profile() {
    return Container(
      key: const ValueKey(3),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "About You", 
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Text("Help us personalize your journey.", style: TextStyle(color: Colors.white38)),
          const SizedBox(height: 50),
          const Text("YOUR STATUS", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 15),
          Row(
            children: [
              _buildChoiceButton("Couple", _userType == "Couple", () => setState(() => _userType = "Couple")),
              const SizedBox(width: 15),
              _buildChoiceButton("Single", _userType == "Single", () => setState(() => _userType = "Single")),
            ],
          ),
          const SizedBox(height: 40),
          const Text("YOUR SEXUALITY", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _sexuality,
                isExpanded: true,
                dropdownColor: const Color(0xFF1B1A2E),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                hint: const Text("Select option", style: TextStyle(color: Colors.white24)),
                items: ["Straight", "Lesbian", "Gay"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _sexuality = val),
              ),
            ),
          ),
          const SizedBox(height: 60),
          Center(child: _buildPrimaryButton("CONTINUE", _nextStep, isEnabled: _userType != null && _sexuality != null)),
        ],
      ),
    );
  }

  Widget _buildStep4QuizStart() {
    return Container(
      key: const ValueKey(4),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Let's spice things up!", 
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Icon(Icons.whatshot_rounded, size: 100, color: Colors.orangeAccent),
          const SizedBox(height: 60),
          _buildPrimaryButton("START QUIZ", _nextStep),
        ],
      ),
    );
  }

  Widget _buildStep5QuizQuestions() {
    int currentQIndex = _quizAnswers.length;
    if (currentQIndex >= _quizQuestions.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _nextStep());
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      key: const ValueKey(5),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("STEP ${currentQIndex + 1}/${_quizQuestions.length}", style: const TextStyle(color: Colors.white24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Text(
            _quizQuestions[currentQIndex], 
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.white, height: 1.4), 
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          ...["Strongly Disagree", "Disagree", "Agree", "Strongly Agree"].map((option) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 15),
                child: ElevatedButton(
                  onPressed: () => setState(() => _quizAnswers[currentQIndex.toString()] = option),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _quizAnswers[currentQIndex.toString()] == option ? Colors.pinkAccent : Colors.white.withOpacity(0.05),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: _quizAnswers[currentQIndex.toString()] == option ? Colors.pinkAccent : Colors.white12),
                    ),
                  ),
                  child: Text(option, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildStep6Result() {
    return Container(
      key: const ValueKey(6),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Your Intimacy Score", 
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 50),
          Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox(
                width: 200, 
                height: 200, 
                child: CircularProgressIndicator(
                  value: 0.85, 
                  strokeWidth: 15, 
                  color: Colors.pinkAccent,
                  backgroundColor: Colors.white10,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("85%", style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text("COMPATIBLE", style: TextStyle(color: Colors.white38, letterSpacing: 2, fontSize: 10)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 50),
          const Text(
            "You are ready for a new level of discovery.", 
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 80),
          _buildPrimaryButton("ACTIVATE MY PROFILE", _saveProfileAndComplete),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(String text, VoidCallback onPressed, {bool isEnabled = true}) {
    return ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.pinkAccent.withOpacity(0.2),
        padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: isEnabled ? 10 : 0,
        shadowColor: Colors.pinkAccent.withOpacity(0.5),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    );
  }

  Widget _buildChoiceButton(String text, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: isSelected ? Colors.pinkAccent : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isSelected ? Colors.pinkAccent : Colors.white10),
          ),
          child: Center(
            child: Text(
              text, 
              style: TextStyle(color: isSelected ? Colors.white : Colors.white54, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
