import 'package:flutter/material.dart';
import 'theme.dart';
import 'workout.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, required this.onSettings});
  final VoidCallback onSettings;
  @override
  State<Dashboard> createState()=>_DashboardState();
}
class _DashboardState extends State<Dashboard> {
  WorkoutDraft? draft;
  Future<void> openWorkout() async {
    draft ??= WorkoutDraft.initial();
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => WorkoutScreen(draft:draft!)));
    if(mounted)setState((){});
  }
  void pending(BuildContext context, String feature) {
    showModalBottomSheet<void>(context: context, builder: (context) => SafeArea(
      child: Padding(padding: const EdgeInsets.all(24), child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(feature, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          const Text('This feature is not migrated yet. Your existing data remains in the original Repwise app.'),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      )),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const weekdays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return Scaffold(
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(padding: const EdgeInsets.fromLTRB(16,12,16,24), children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${weekdays[now.weekday-1]}, ${now.day} ${months[now.month-1]}', style: TextStyle(color: colors.onSurfaceVariant)),
              Text('repwise.', style: theme.textTheme.headlineMedium),
            ])),
            IconButton(tooltip: 'Appearance', onPressed: widget.onSettings, icon: const Icon(Icons.settings_outlined)),
          ]),
          const SizedBox(height: 20),
          Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text('NEXT WORKOUT', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 1))), const Text('Cycle 1 · Day 1/5', style: TextStyle(fontSize: 11))]),
            const SizedBox(height: 8),
            Text('Chest + Triceps', style: theme.textTheme.titleLarge),
            Text('4 exercises · 9 working sets', style: TextStyle(color: colors.onSurfaceVariant)),
            const SizedBox(height: 20),
            Row(children: [
              SizedBox(width: 100, height: 100, child: Stack(alignment: Alignment.center, children: [
                for (final size in [100.0, 76.0, 52.0])
                  SizedBox.square(dimension: size, child: CircularProgressIndicator(value: size==100 ? (draft?.completed??0)/(draft?.total??9) : 0, strokeWidth: 7, backgroundColor: colors.outlineVariant)),
                Text('${((draft?.completed??0)/(draft?.total??9)*100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
              ])),
              const SizedBox(width: 16),
              Expanded(child: Column(children: [
                ProgressMetric(label:'Working sets', value:'${draft?.completed??0}/${draft?.total??9}', fraction:(draft?.completed??0)/(draft?.total??9)),
                SizedBox(height: 10),
                ProgressMetric(label:'Cycle', value:'0/4'),
                SizedBox(height: 10),
                ProgressMetric(label:'Active days', value:'0/7'),
              ])),
            ]),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: draft?.finished==true?null:openWorkout, icon: const Icon(Icons.play_arrow_rounded), label: Text(draft?.finished==true?'Workout finished':draft==null?'Start workout':'Resume workout'))),
          ])),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: MetricTile(title:'Body weight', value:'— kg', subtitle:'Log weigh-in', icon:Icons.monitor_weight_outlined, onTap: () => pending(context,'Body weight'))),
            const SizedBox(width: 12),
            Expanded(child: MetricTile(title:'Running', value:'0 km', subtitle:'Last 7 days', icon:Icons.directions_run, onTap: () => pending(context,'Cardio'))),
          ]),
          const SizedBox(height: 12),
          Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text('Training activity', style: theme.textTheme.titleMedium)), Text('7 DAYS', style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant))]),
            const SizedBox(height: 16),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Stat(value:'0', label:'Workouts'), Stat(value:'0', label:'Working sets'), Stat(value:'0/7', label:'Active days'),
            ]),
            const SizedBox(height: 20),
            Row(children: List.generate(7, (i) {
              final day = now.subtract(Duration(days: 6-i));
              return Expanded(child: Column(children: [
                Container(width: 18, height: 44, decoration: BoxDecoration(color: colors.outlineVariant.withOpacity(.45), borderRadius: BorderRadius.circular(5))),
                const SizedBox(height: 6),
                Text(weekdays[day.weekday-1].substring(0,2), style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant)),
              ]));
            })),
          ])),
          const SizedBox(height: 20),
          Text('Your training', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final item in <(String,IconData)>[('My routine',Icons.fitness_center),('History',Icons.history),('Progress',Icons.show_chart),('Records',Icons.emoji_events_outlined)])
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Material(
              color: colors.surface, borderRadius: BorderRadius.circular(12),
              child: ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), leading: Icon(item.$2,color: colors.primary), title: Text(item.$1), trailing: const Icon(Icons.chevron_right), onTap: () => pending(context,item.$1)),
            )),
          const SizedBox(height: 8),
          Text('Preview · Default routine and empty metrics. Existing data is not connected yet.', style: TextStyle(fontSize: 12,color: colors.onSurfaceVariant)),
        ]),
      ))),
    );
  }
}
class Surface extends StatelessWidget {
  const Surface({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(RepwiseTheme.space),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(RepwiseTheme.radius)),
    child: child,
  );
}
class ProgressMetric extends StatelessWidget {
  const ProgressMetric({super.key, required this.label, required this.value,this.fraction=0});
  final String label, value;
  final double fraction;
  @override
  Widget build(BuildContext context) => Column(children: [
    Row(children: [Expanded(child: Text(label, style: const TextStyle(fontSize: 12))), Text(value, style: const TextStyle(fontSize: 12,fontWeight: FontWeight.w600))]),
    const SizedBox(height: 5),
    LinearProgressIndicator(value: fraction, minHeight: 5, borderRadius: BorderRadius.circular(8)),
  ]);
}
class MetricTile extends StatelessWidget {
  const MetricTile({super.key,required this.title,required this.value,required this.subtitle,required this.icon,required this.onTap});
  final String title,value,subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(color: colors.surface,borderRadius: BorderRadius.circular(16),child: InkWell(
      borderRadius: BorderRadius.circular(16),onTap:onTap,
      child: Padding(padding: const EdgeInsets.all(14),child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
        Row(children: [Icon(icon,color: colors.primary,size: 20),const Spacer(),const Icon(Icons.add,size: 18)]),
        const SizedBox(height: 12),Text(title,style: TextStyle(color: colors.onSurfaceVariant,fontSize: 12)),
        Text(value,style: Theme.of(context).textTheme.titleLarge),const SizedBox(height: 4),
        Text(subtitle,style: TextStyle(color: colors.onSurfaceVariant,fontSize: 11)),
      ])),
    ));
  }
}
class Stat extends StatelessWidget {
  const Stat({super.key,required this.value,required this.label});
  final String value,label;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
    Text(value,style: Theme.of(context).textTheme.titleLarge),
    Text(label,style: TextStyle(fontSize: 11,color: Theme.of(context).colorScheme.onSurfaceVariant)),
  ]);
}
