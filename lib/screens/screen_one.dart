import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

// --- DATA MODEL -----------------------------------------------------------
class RewardProfile {
  // Fields used for both image‑based and manual entry
  double riskIndexScore; // 0‑100
  int burstUnlocksPerHour;
  double highStimAppsPercentage; // 0‑100
  int productivityDrops;
  double nightUseHours;
  String suggestedActivity;
  bool activityCompleted;
  int focusCapacityMinutes;
  int focusGoalMinutes;
  String recentMood;
  String copingTip;
  double contractAdherenceScore; // 0‑100
  String sleepMoodInsight;

  RewardProfile({
    required this.riskIndexScore,
    required this.burstUnlocksPerHour,
    required this.highStimAppsPercentage,
    required this.productivityDrops,
    required this.nightUseHours,
    required this.suggestedActivity,
    required this.activityCompleted,
    required this.focusCapacityMinutes,
    required this.focusGoalMinutes,
    required this.recentMood,
    required this.copingTip,
    required this.contractAdherenceScore,
    required this.sleepMoodInsight,
  });

  // Mock data used when the user picks an image – mimics the original behaviour
  static RewardProfile mock = RewardProfile(
    riskIndexScore: 72.5,
    burstUnlocksPerHour: 12,
    highStimAppsPercentage: 65.0,
    productivityDrops: 8,
    nightUseHours: 1.5,
    suggestedActivity: "10 mins of drawing",
    activityCompleted: false,
    focusCapacityMinutes: 12,
    focusGoalMinutes: 20,
    recentMood: "Irritable",
    copingTip: "Take 3 deep breaths",
    contractAdherenceScore: 85.0,
    sleepMoodInsight: "Late use > 60 min correlates with irritability.",
  );
}

// -------------------------------------------------------------------------
class ScreenOne extends StatefulWidget {
  const ScreenOne({super.key});

  @override
  State<ScreenOne> createState() => _ScreenOneState();
}

class _ScreenOneState extends State<ScreenOne> {
  // UI state ---------------------------------------------------------------
  bool _dataProcessed = false; // shows output when true
  bool _useManual = false; // toggle between image and manual entry

  // Image handling ----------------------------------------------------------
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Manual entry controllers ------------------------------------------------
  final TextEditingController _burstController = TextEditingController();
  final TextEditingController _highStimController = TextEditingController();
  final TextEditingController _prodDropController = TextEditingController();
  final TextEditingController _nightUseController = TextEditingController();

  // Current profile (either mock or user‑filled) ---------------------------
  late RewardProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = RewardProfile.mock; // start with mock data for image flow
  }

  @override
  void dispose() {
    _burstController.dispose();
    _highStimController.dispose();
    _prodDropController.dispose();
    _nightUseController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        // Populate manual fields with mock values for convenience
        _burstController.text = RewardProfile.mock.burstUnlocksPerHour.toString();
        _highStimController.text = RewardProfile.mock.highStimAppsPercentage.toString();
        _prodDropController.text = RewardProfile.mock.productivityDrops.toString();
        _nightUseController.text = RewardProfile.mock.nightUseHours.toString();
        // Use the mock profile for output
        _profile = RewardProfile.mock;
        // Simulate a short processing delay
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              _dataProcessed = true;
            });
          }
        });
      });
    }
  }

  // ---------------------------------------------------------------------
  void _calculateManualRisk() {
    setState(() {
      // Parse user input safely
      int burst = int.tryParse(_burstController.text) ?? 0;
      double highStim = double.tryParse(_highStimController.text) ?? 0.0;
      int prodDrop = int.tryParse(_prodDropController.text) ?? 0;
      double nightUse = double.tryParse(_nightUseController.text) ?? 0.0;

      // Basic risk calculation – same weights as screen_two.dart
      double rawScore = (burst * 2.0) + (highStim * 0.5) + (prodDrop * 3.0) + (nightUse * 10.0);
      double risk = rawScore.clamp(0.0, 100.0);

      // Populate a new profile based on the entered values
      _profile = RewardProfile(
        riskIndexScore: risk,
        burstUnlocksPerHour: burst,
        highStimAppsPercentage: highStim,
        productivityDrops: prodDrop,
        nightUseHours: nightUse,
        // The rest are blank or derived for manual entry flow
        suggestedActivity: "",
        activityCompleted: false,
        focusCapacityMinutes: 0,
        focusGoalMinutes: 0,
        recentMood: "",
        copingTip: "",
        contractAdherenceScore: 0,
        sleepMoodInsight: "",
      );

      // Add simple recommendations based on risk
      if (risk > 70) {
        _profile.suggestedActivity = "15 mins outdoor play";
        _profile.recentMood = "High Stress";
        _profile.copingTip = "Disconnect for 1 hour";
      } else if (risk > 40) {
        _profile.suggestedActivity = "Read a book chapter";
        _profile.recentMood = "Moderate";
        _profile.copingTip = "Take a short walk";
      } else {
        _profile.suggestedActivity = "Keep up the good work!";
        _profile.recentMood = "Calm";
        _profile.copingTip = "Stay hydrated";
      }

      _dataProcessed = true;
    });
  }

  // UI helpers -------------------------------------------------------------
  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 15.h, bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.grey[300])),
          Divider(color: Colors.grey[700], height: 10.h),
        ],
      ),
    );
  }

  Widget _metricRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 13.sp, color: Colors.grey[500]))),
          Text(value, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: valueColor ?? Colors.grey[300])),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller, {String suffix = ''}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12.sp, color: Colors.grey[500])),
          SizedBox(height: 5.h),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(color: Colors.white, fontSize: 14.sp),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF2C2C2C),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: BorderSide.none),
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              suffixText: suffix,
              suffixStyle: TextStyle(color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputState() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Picker Section
          Container(
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.grey[800]!),
            ),
            child: Column(
              children: [
                Icon(Icons.camera_alt_outlined, size: 48.r, color: Colors.grey[400]),
                SizedBox(height: 10.h),
                Text("Upload Usage Screenshot", style: TextStyle(color: Colors.grey[300], fontSize: 16.sp, fontWeight: FontWeight.w600)),
                SizedBox(height: 5.h),
                Text("Auto-analyze screen time data", style: TextStyle(color: Colors.grey[600], fontSize: 12.sp)),
                SizedBox(height: 15.h),
                ElevatedButton(
                  onPressed: _pickImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                    foregroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  ),
                  child: const Text("Choose Image"),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 25.h),
          Row(children: [
            Expanded(child: Divider(color: Colors.grey[800])),
            Padding(padding: EdgeInsets.symmetric(horizontal: 10.w), child: Text("OR MANUAL ENTRY", style: TextStyle(color: Colors.grey[600], fontSize: 12.sp))),
            Expanded(child: Divider(color: Colors.grey[800])),
          ]),
          SizedBox(height: 25.h),

          _inputField("Burst Unlocks (<2 min gaps)", _burstController, suffix: "times/hr"),
          _inputField("High-Stimulation Apps", _highStimController, suffix: "% time"),
          _inputField("Productivity Drops", _prodDropController, suffix: "events"),
          _inputField("Night Use (after 10 PM)", _nightUseController, suffix: "hours"),

          SizedBox(height: 20.h),
          ElevatedButton(
            onPressed: _calculateManualRisk,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[600],
              foregroundColor: Colors.grey[100],
              padding: EdgeInsets.symmetric(vertical: 15.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text("Calculate Risk Score", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputState() {
    final data = _profile;
    // Determine color based on risk level (Grey scale)
    Color riskColor;
    if (data.riskIndexScore > 70) {
      riskColor = Colors.white; // High risk - brightest
    } else if (data.riskIndexScore > 40) {
      riskColor = Colors.grey[400]!; // Moderate risk
    } else {
      riskColor = Colors.grey[700]!; // Low risk - darkest
    }

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      children: [
        // Header score ----------------------------------------------------
        Center(
          child: Column(
            children: [
              Container(
                width: 100.r,
                height: 100.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle, 
                  border: Border.all(color: riskColor, width: 4.r), 
                  color: const Color(0xFF1E1E1E)
                ),
                child: Center(child: Text(data.riskIndexScore.toStringAsFixed(0), style: TextStyle(fontSize: 36.sp, fontWeight: FontWeight.bold, color: Colors.white))),
              ),
              SizedBox(height: 10.h),
              Text(
                data.riskIndexScore > 70 ? 'HIGH RISK' : (data.riskIndexScore > 40 ? 'MODERATE RISK' : 'LOW RISK'),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.grey[400], letterSpacing: 1.5),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        // Metrics & recommendations --------------------------------------
        Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(20.r)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader('Analysis'),
              _metricRow('Burst Unlocks', '${data.burstUnlocksPerHour}/hr'),
              _metricRow('High‑Stim Apps', '${data.highStimAppsPercentage.toStringAsFixed(0)}%'),
              _metricRow('Productivity Drops', '${data.productivityDrops}'),
              _metricRow('Night Use', '${data.nightUseHours} hrs'),
              _sectionHeader('Recommendations'),
              _metricRow('Suggested Activity', data.suggestedActivity),
              _metricRow('Mood', data.recentMood),
              _metricRow('Tip', data.copingTip),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF121212),
        title: Text('Reward Profile', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, size: 24.r),
            onPressed: () {
              setState(() {
                _dataProcessed = false;
                _selectedImage = null;
                _useManual = false;
                _burstController.clear();
                _highStimController.clear();
                _prodDropController.clear();
                _nightUseController.clear();
                _profile = RewardProfile.mock;
              });
            },
          ),
          Padding(padding: EdgeInsets.only(right: 16.w), child: Icon(Icons.settings, size: 24.r)),
        ],
      ),
      body: _dataProcessed ? _buildOutputState() : _buildInputState(),
    );
  }
}