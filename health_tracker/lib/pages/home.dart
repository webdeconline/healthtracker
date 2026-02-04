import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/healthdata.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

//de state van de homepagina
class _HomePageState extends State<HomePage> {
  static const Color kPrimary = Color(0xFF3B82F6);
  static const Color kBg = Color(0xFFF6F7FB);

  // ----------------- DIALOOGEN ----------------- //
  //gewicht
  void _editWeight(BuildContext context, String currentWeight) async {
    final controller = TextEditingController(text: currentWeight);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit weight'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'kg'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      context.read<HealthData>().updateWeight(result);
    }
  }

  //hartslag
  void _editHeartRate(BuildContext context, String heartRate) async {
    final controller = TextEditingController(text: heartRate);

    final newValue = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit heart rate'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'bpm'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newValue != null && newValue.isNotEmpty) {
      context.read<HealthData>().updateHeartRate(newValue);
    }
  }

  //lengte
  void _editHeight(BuildContext context, String currentHeight) async {
    final controller = TextEditingController(text: currentHeight);

    final newValue = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit height'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'cm'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newValue != null && newValue.isNotEmpty) {
      context.read<HealthData>().updateHeight(newValue);
    }
  }

  //calorieën
  void _editCalories(BuildContext context, String currentCalories) async {
    final controller = TextEditingController(text: currentCalories);

    final newValue = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit calorie intake'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'kcal'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newValue != null && newValue.isNotEmpty) {
      context.read<HealthData>().updateCalorieIntake(newValue);
    }
  }

  // ----------------- BUILD ----------------- //
  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthData>();

    final currentWeight = health.weight;
    final currentHeartRate = health.heartRate;
    final currentHeight = health.heightCm;
    final currentCalories = health.calorieIntake;
    final bmiValue = health.bmi;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        title: const Text(
          'Health Tracker',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Today',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _editWeight(context, currentWeight),
                    child: HomeInfoCard(
                      title: 'Current weight',
                      value: '$currentWeight kg',
                      icon: Icons.monitor_weight,
                      accent: const Color(0xFFF59E0B),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _editHeartRate(context, currentHeartRate),
                    child: HomeInfoCard(
                      title: 'Heart rate',
                      value: '$currentHeartRate bpm',
                      icon: Icons.favorite,
                      accent: const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _editHeight(context, currentHeight),
                    child: HomeInfoCard(
                      title: 'BMI',
                      value: bmiValue == 0 ? '--' : bmiValue.toStringAsFixed(1),
                      icon: Icons.calculate,
                      accent: const Color(0xFF3B82F6),
                      //subtitle: 'Height: $currentHeight cm',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _editCalories(context, currentCalories),
                    child: HomeInfoCard(
                      title: 'Calory intake',
                      value: '$currentCalories kcal',
                      icon: Icons.local_fire_department,
                      accent: const Color(0xFF8B5CF6),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Daily Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: SmallSummaryCard(
                    title: 'Steps',
                    value: '8500',
                    icon: Icons.directions_walk,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: SmallSummaryCard(
                    title: 'Active',
                    value: '43 min',
                    icon: Icons.timer,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: SmallSummaryCard(
                    title: 'Kcal',
                    value: '367',
                    icon: Icons.local_fire_department,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------- CARDS ----------------- //
//hier is de code voor de cards
class HomeInfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
  final String? subtitle;

  const HomeInfoCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // ❌ height weg
      constraints: const BoxConstraints(
        minHeight: 122,
      ), // ✅ minimum, mag groter worden
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // ✅ laat groeien indien nodig
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent),
              ),
              const Spacer(),
              Icon(Icons.edit, size: 18, color: Colors.black.withOpacity(0.35)),
            ],
          ),
          const SizedBox(height: 10),

          Text(title, style: const TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 6),

          // ✅ voorkomt overflow bij grotere tekst
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),

          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis, // ✅ nooit overflow
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ],
        ],
      ),
    );
  }
}

//hier is de code voor de kleine samenvattingskaarten
class SmallSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const SmallSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 76), // ✅ lager dan vroeger
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ), // ✅ minder padding
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF0F172A)), // ✅ kleiner
          const SizedBox(height: 4), // ✅ kleiner
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ), // ✅ kleiner
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ), // ✅ kleiner
          ),
        ],
      ),
    );
  }
}
