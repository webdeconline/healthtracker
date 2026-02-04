import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ActivityItem {
  final IconData icon;
  final String title;
  final String info;
  final String date;
  final String calories;

  final int minutes;
  final double km;
  final int cal;

  ActivityItem({
    required this.icon,
    required this.title,
    required this.info,
    required this.date,
    required this.calories,
    required this.minutes,
    required this.km,
    required this.cal,
  });
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  static const Color kBg = Color(0xFFF6F7FB);
  static const Color kPrimary = Color(0xFF3B82F6);

  final List<ActivityItem> recentActivities = [
    ActivityItem(
      icon: Icons.directions_run,
      title: 'Morning run',
      info: '03:24 • 5.2 KM',
      date: 'Today, 7:30 AM',
      calories: '310',
      minutes: 3,
      km: 5.2,
      cal: 310,
    ),
    ActivityItem(
      icon: Icons.pool,
      title: 'Pool Session',
      info: '28:15 • 1.2 KM',
      date: '2 days ago, 08:00 AM',
      calories: '280',
      minutes: 28,
      km: 1.2,
      cal: 280,
    ),
    ActivityItem(
      icon: Icons.directions_bike,
      title: 'Evening Bike Ride',
      info: '05:00 • 3.8 KM',
      date: '3 days ago, 5:30 PM',
      calories: '420',
      minutes: 5,
      km: 3.8,
      cal: 420,
    ),
  ];

  void _addActivity(IconData icon, String typeName) async {
    final titleC = TextEditingController(text: typeName);
    final timeC = TextEditingController();
    final kmC = TextEditingController();
    final calC = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add $typeName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: timeC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Minutes'),
            ),
            TextField(
              controller: kmC,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Distance (km)'),
            ),
            TextField(
              controller: calC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Calories'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final minutes = int.tryParse(timeC.text.trim()) ?? 0;
    final km = double.tryParse(kmC.text.trim().replaceAll(',', '.')) ?? 0.0;
    final cal = int.tryParse(calC.text.trim()) ?? 0;

    setState(() {
      recentActivities.insert(
        0,
        ActivityItem(
          icon: icon,
          title: titleC.text.trim().isEmpty ? typeName : titleC.text.trim(),
          info: '$minutes min • ${km.toStringAsFixed(1)} KM',
          date: 'Today',
          calories: '$cal',
          minutes: minutes,
          km: km,
          cal: cal,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final shownActivities = recentActivities.take(3).toList();
    final workouts = recentActivities.length;
    final totalMin = recentActivities.fold(0, (s, a) => s + a.minutes);
    final totalKm = recentActivities.fold(0.0, (s, a) => s + a.km);
    final totalCal = recentActivities.fold(0, (s, a) => s + a.cal);
    final hours = (totalMin / 60).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        title: const Text(
          'Activity',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                ActivityTypeCard(
                  icon: Icons.directions_run,
                  label: 'Running',
                  onTap: () => _addActivity(Icons.directions_run, 'Running'),
                ),
                ActivityTypeCard(
                  icon: Icons.pool,
                  label: 'Swimming',
                  onTap: () => _addActivity(Icons.pool, 'Swimming'),
                ),
                ActivityTypeCard(
                  icon: Icons.directions_bike,
                  label: 'Biking',
                  onTap: () => _addActivity(Icons.directions_bike, 'Biking'),
                ),
                ActivityTypeCard(
                  icon: Icons.directions_walk,
                  label: 'Walking',
                  onTap: () => _addActivity(Icons.directions_walk, 'Walking'),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Text(
              'Recent Activities',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withOpacity(0.06)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: List.generate(
                  shownActivities.isEmpty ? 0 : shownActivities.length * 2 - 1,
                  (i) {
                    if (i.isOdd)
                      return Divider(
                        height: 1,
                        color: Colors.black.withOpacity(0.06),
                      );
                    final index = i ~/ 2;
                    final a = shownActivities[index];

                    return ActivityListItem(
                      icon: a.icon,
                      title: a.title,
                      info: a.info,
                      date: a.date,
                      calories: a.calories,
                      onDelete: () {
                        setState(() => recentActivities.remove(a));
                      },
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              'This Month',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MonthStatCard(
                  value: '$workouts',
                  label: 'Workouts',
                  color: const Color(0xFFEFF6FF),
                ),
                MonthStatCard(
                  value: '$hours hrs',
                  label: 'Active Time',
                  color: const Color(0xFFF0FDF4),
                ),
                MonthStatCard(
                  value: '${totalKm.toStringAsFixed(1)} km',
                  label: 'Distance',
                  color: const Color(0xFFFFF7ED),
                ),
                MonthStatCard(
                  value: '$totalCal',
                  label: 'Burned',
                  color: const Color(0xFFFFF1F2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityTypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ActivityTypeCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          height: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 44, color: const Color(0xFF0F172A)),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class ActivityListItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String info;
  final String date;
  final String calories;
  final VoidCallback onDelete;

  const ActivityListItem({
    super.key,
    required this.icon,
    required this.title,
    required this.info,
    required this.date,
    required this.calories,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFF1F5F9),
        child: Icon(icon, color: const Color(0xFF0F172A)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          Text(
            date,
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
      trailing: SizedBox(
        width: 70,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: onDelete,
              child: const Icon(
                Icons.close,
                size: 18,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              calories,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
      ),
      isThreeLine: true,
    );
  }
}

class MonthStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const MonthStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
