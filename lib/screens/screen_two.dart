import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// --- DATA MODEL ---
class DopamineRiskData {
  // Feature 1: Risk Index
  double riskIndexScore; // 0-100
  int burstUnlocksPerHour;
  double highStimAppsPercentage;
  int productivityDrops;
  double nightUseHours;

  // Feature 2: Healthy Swap
  String suggestedActivity;
  bool activityCompleted;

  // Feature 3: Focus
  int focusCapacityMinutes;
  int focusGoalMinutes;

  // Feature 4: Emotions
  String recentMood;
  String copingTip;

  // Feature 5: Contract
  double contractAdherenceScore; // 0-100

  // Feature 6: Sleep-Mood
  String sleepMoodInsight;

  DopamineRiskData({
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

  static DopamineRiskData mock = DopamineRiskData(
    riskIndexScore: 72.5,
    burstUnlocksPerHour: 12,
    highStimAppsPercentage: 65.0, // Changed to 0-100 scale for input convenience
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

class ScreenTwo extends StatefulWidget {
  const ScreenTwo({super.key});

  @override
  State<ScreenTwo> createState() => _ScreenTwoState();
}

class _ScreenTwoState extends State<ScreenTwo> {
  late DopamineRiskData _data;

  // Controllers for Inputs
  final TextEditingController _burstController = TextEditingController();
  final TextEditingController _highStimController = TextEditingController();
  final TextEditingController _prodDropController = TextEditingController();
  final TextEditingController _nightUseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _data = DopamineRiskData.mock;
    _populateControllers();
  }

  void _populateControllers() {
    _burstController.text = _data.burstUnlocksPerHour.toString();
    _highStimController.text = _data.highStimAppsPercentage.toString();
    _prodDropController.text = _data.productivityDrops.toString();
    _nightUseController.text = _data.nightUseHours.toString();
  }

  @override
  void dispose() {
    _burstController.dispose();
    _highStimController.dispose();
    _prodDropController.dispose();
    _nightUseController.dispose();
    super.dispose();
  }

  void _calculateRisk() {
    setState(() {
      // Parse inputs
      int burst = int.tryParse(_burstController.text) ?? 0;
      double highStim = double.tryParse(_highStimController.text) ?? 0.0;
      int prodDrop = int.tryParse(_prodDropController.text) ?? 0;
      double nightUse = double.tryParse(_nightUseController.text) ?? 0.0;

      // Update Data Object
      _data.burstUnlocksPerHour = burst;
      _data.highStimAppsPercentage = highStim;
      _data.productivityDrops = prodDrop;
      _data.nightUseHours = nightUse;

      // Calculate Risk Index
      // Formula: RiskIndex = w1*Burst + w2*HighStim + w3*ProdDrop + w4*NightUse
      // Weights (Arbitrary for simulation):
      // w1 (Burst) = 2.0
      // w2 (HighStim) = 0.5
      // w3 (ProdDrop) = 3.0
      // w4 (NightUse) = 10.0

      double rawScore = (burst * 2.0) + (highStim * 0.5) + (prodDrop * 3.0) + (nightUse * 10.0);
      
      // Normalize to 0-100 (Clamping)
      _data.riskIndexScore = rawScore.clamp(0.0, 100.0);

      // Update suggestions based on risk
      if (_data.riskIndexScore > 70) {
        _data.suggestedActivity = "15 mins of outdoor play";
        _data.recentMood = "High Stress";
        _data.copingTip = "Disconnect for 1 hour";
      } else if (_data.riskIndexScore > 40) {
        _data.suggestedActivity = "Read a book chapter";
        _data.recentMood = "Moderate";
        _data.copingTip = "Take a short walk";
      } else {
        _data.suggestedActivity = "Keep up the good work!";
        _data.recentMood = "Calm";
        _data.copingTip = "Stay hydrated";
      }
    });
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.grey[400])),
          Divider(color: Colors.grey[800], height: 10.h),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              suffixText: suffix,
              suffixStyle: TextStyle(color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Dark Grey Background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF121212),
        title: Text('Dopamine Risk Simulator', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        children: [
          // 1. INPUT FORM
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.grey[800]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Enter Usage Data", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 15.h),
                Row(
                  children: [
                    Expanded(child: _inputField("Burst Unlocks/Hr", _burstController)),
                    SizedBox(width: 10.w),
                    Expanded(child: _inputField("High Stim Apps %", _highStimController, suffix: '%')),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _inputField("Prod. Drops", _prodDropController)),
                    SizedBox(width: 10.w),
                    Expanded(child: _inputField("Night Use (Hrs)", _nightUseController, suffix: 'h')),
                  ],
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _calculateRisk,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    ),
                    child: Text("Calculate Risk Index", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 25.h),

          // 2. RESULTS HEADER
          Center(
            child: Column(
              children: [
                Container(
                  width: 100.r,
                  height: 100.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _data.riskIndexScore > 70 ? Colors.redAccent : (_data.riskIndexScore > 40 ? Colors.orangeAccent : Colors.greenAccent), 
                      width: 4.r
                    ),
                    color: const Color(0xFF1E1E1E),
                  ),
                  child: Center(
                    child: Text(
                      _data.riskIndexScore.toStringAsFixed(0),
                      style: TextStyle(fontSize: 36.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  _data.riskIndexScore > 70 ? 'HIGH RISK' : (_data.riskIndexScore > 40 ? 'MODERATE RISK' : 'LOW RISK'),
                  style: TextStyle(
                    fontSize: 16.sp, 
                    fontWeight: FontWeight.bold, 
                    color: _data.riskIndexScore > 70 ? Colors.redAccent : (_data.riskIndexScore > 40 ? Colors.orangeAccent : Colors.greenAccent),
                    letterSpacing: 1.5
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),

          // 3. DETAILED METRICS & INSIGHTS
          Container(
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Analysis'),
                _metricRow('Burst Unlocks', '${_data.burstUnlocksPerHour}/hr'),
                _metricRow('High-Stim Apps', '${_data.highStimAppsPercentage.toStringAsFixed(0)}%'),
                _metricRow('Productivity Drops', '${_data.productivityDrops}'),
                _metricRow('Night Use', '${_data.nightUseHours} hrs'),

                _sectionHeader('Recommendations'),
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2C),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: Colors.amber, size: 24.r),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Suggested Activity:', style: TextStyle(fontSize: 12.sp, color: Colors.grey[500])),
                            Text(_data.suggestedActivity, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                _sectionHeader('Contextual Insights'),
                _metricRow('Predicted Mood', _data.recentMood),
                _metricRow('Tip', _data.copingTip, valueColor: Colors.grey[400]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
