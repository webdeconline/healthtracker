import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/healthdata.dart';
import '../model/ai_tips.dart';
import '../services/deepseek_service.dart';

//----------Overview page met AI health tips----------//
class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

//----------State class voor OverviewPage----------//
class _OverviewPageState extends State<OverviewPage> {
  //de kleuren voor de pagina
  static const Color kBg = Color(0xFFF6F7FB);
  static const Color kPrimary = Color(0xFF3B82F6);

  //de service om AI tips te genereren
  final _ai = DeepSeekService();
  AiTips? _aiTips;
  bool _loadingTips = false;
  String? _tipsError;

  //om niet constant AI te callen bij elke rebuild
  String _lastWeight = '';
  String _lastHeart = '';
  String _lastWater = '';
  String _lastSleep = '';

  //checkt of er veranderingen zijn in de health data en laadt indien nodig nieuwe AI tips
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final health = context.watch<HealthData>();

    final w = health.weight;
    final h = health.heartRate;
    final wa = health.waterIntake;
    final s = health.sleepHours;

    final changed =
        w != _lastWeight ||
        h != _lastHeart ||
        wa != _lastWater ||
        s != _lastSleep;

    if (changed) {
      _lastWeight = w;
      _lastHeart = h;
      _lastWater = wa;
      _lastSleep = s;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadAiTips();
      });
    }
  }

  //functie om waterinname te bewerken via een dialog
  Future<void> _editWaterIntake(
    BuildContext context,
    String currentWater,
  ) async {
    final controller = TextEditingController(text: currentWater);
    //dialog tonen met een textfield om waterinname aan te passen
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit water intake'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'L'),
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
    //result verwerken en waterinname updatenin de health data
    if (result == null) return;
    final parsed = double.tryParse(result.replaceAll(',', '.'));
    if (parsed == null) return;
    if (!mounted) return;
    context.read<HealthData>().updateWaterIntake(parsed.toStringAsFixed(1));
  }

  //functie om slaapuren te bewerken via een dialog
  Future<void> _editSleepHours(
    BuildContext context,
    String currentSleep,
  ) async {
    final controller = TextEditingController(text: currentSleep);
    //dialog tonen met een textfield om slaapuren aan te passen
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit sleep'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'h'),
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
    //result verwerken en slaapuren updaten in de health data
    if (result == null) return;
    final parsed = double.tryParse(result.replaceAll(',', '.'));
    if (parsed == null) return;
    if (!mounted) return;
    context.read<HealthData>().updateSleepHours(parsed.toStringAsFixed(1));
  }

  //functie om AI tips te laden op basis van de huidige health data
  Future<void> _loadAiTips() async {
    if (_loadingTips) return;

    setState(() {
      _loadingTips = true;
      _tipsError = null;
    });
    //AI tips genereren via de service en updaten in de state
    try {
      final health = context.read<HealthData>();

      final tips = await _ai.generateHealthTips(
        weight: health.weight,
        heartRate: health.heartRate,
        waterIntake: health.waterIntake,
        sleepHours: health.sleepHours,
        heightCm: health.heightCm,
        calorieIntake: health.calorieIntake,
        bmi: health.bmi == 0 ? "0" : health.bmi.toStringAsFixed(1),
      );
      //checken of de widget nog steeds in de widget tree zit voordat we de state updaten
      if (!mounted) return;
      setState(() => _aiTips = tips);
    } catch (e) {
      if (!mounted) return;
      setState(() => _tipsError = e.toString());
    } finally {
      if (!mounted) return;
      setState(() => _loadingTips = false);
    }
  }

  //build methode die de UI van de overview pagina opbouwt, inclusief de metric kaarten en AI tips sectie met refresh functionaliteit
  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthData>();
    final currentWeight = health.weight;
    final currentHeartRate = health.heartRate;
    final currentWater = health.waterIntake;
    final currentSleep = health.sleepHours;
    //UI opbouwen met een Scaffold, AppBar, en een body die een RefreshIndicator bevat voor het verversen van AI tips. De body toont de health details in kaarten en de AI tips in een aparte sectie.
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        title: const Text(
          'Overview',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAiTips,
          color: kPrimary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Health Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Detailed summary of your health information',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 18),

                //---HIER ZIJN DE KAARTEN DIE DE GEGEVENS TONEN---//
                //hartslag en gewicht kaarten
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Heart rate',
                        value: '$currentHeartRate bpm',
                        icon: Icons.favorite,
                        accent: const Color(0xFFEF4444),
                        showEditIcon: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCard(
                        title: 'Weight',
                        value: '$currentWeight kg',
                        icon: Icons.monitor_weight,
                        accent: const Color(0xFFF59E0B),
                        showEditIcon: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                //waterinname en slaap kaarten met edit functionaliteit
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _editWaterIntake(context, currentWater),
                        child: MetricCard(
                          title: 'Water intake',
                          value: '$currentWater L',
                          icon: Icons.water_drop,
                          accent: const Color(0xFF3B82F6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _editSleepHours(context, currentSleep),
                        child: MetricCard(
                          title: 'Sleep',
                          value: '$currentSleep h',
                          icon: Icons.nights_stay,
                          accent: const Color(0xFF8B5CF6),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                //AI tips sectie met een titel, een laadindicator tijdens het laden van tips, een foutmelding als er iets misgaat, en de getoonde tips in aparte kaarten
                Row(
                  children: [
                    const Text(
                      'Health Tips (AI)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_loadingTips)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _loadingTips ? null : _loadAiTips,
                      icon: const Icon(
                        Icons.refresh,
                        size: 18,
                        color: kPrimary,
                      ),
                      label: const Text(
                        'Refresh',
                        style: TextStyle(color: kPrimary),
                      ),
                    ),
                  ],
                ),
                //foutmelding tonen als er een fout is bij het laden van tips
                if (_tipsError != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFEF4444),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _tipsError!,
                            style: const TextStyle(color: Color(0xFFEF4444)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                //AI tips tonen in kaarten, of een boodschap als er nog geen tips zijn
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.black.withOpacity(0.06)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  //als er nog geen tips zijn, een boodschap tonen. Anders de tips in aparte kaarten tonen
                  child: _aiTips == null
                      ? const TipTile(
                          title: 'AI tips',
                          subtitle:
                              'Fill in your health values to generate tips.',
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TipTile(
                              title: 'Heart rate',
                              subtitle: _aiTips!.heart,
                            ),
                            const SizedBox(height: 10),
                            TipTile(title: 'Weight', subtitle: _aiTips!.weight),
                            const SizedBox(height: 10),
                            TipTile(title: 'Water', subtitle: _aiTips!.water),
                            const SizedBox(height: 10),
                            TipTile(title: 'Sleep', subtitle: _aiTips!.sleep),
                            const SizedBox(height: 10),
                            TipTile(title: 'BMI', subtitle: _aiTips!.bmi),
                            const SizedBox(height: 10),
                            TipTile(
                              title: 'Calories',
                              subtitle: _aiTips!.calorie,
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
}

//----------Kaart widget voor metrics (Home-style)----------//
class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  // ✅ nieuw
  final bool showEditIcon;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
    this.showEditIcon = true, // standaard
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 92),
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
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const Spacer(),

              // ✅ enkel tonen als je het wil
              if (showEditIcon)
                Icon(
                  Icons.edit,
                  size: 18,
                  color: Colors.black.withOpacity(0.35),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

//----------Widget voor individuele AI tip----------//
class TipTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const TipTile({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF0F172A))),
        ],
      ),
    );
  }
}
