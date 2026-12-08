import 'package:flutter/material.dart';
import 'theme.dart';
import 'workout.dart';
import 'routine.dart';
import 'analytics.dart';
import 'storage.dart';
import 'package:flutter/services.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, required this.onSettings});
  final VoidCallback onSettings;
  @override
  State<Dashboard> createState()=>_DashboardState();
}
class _DashboardState extends State<Dashboard> {
  WorkoutDraft? draft;
  bool loading=true,blocked=false,saveError=false;
  Future<void> queue=Future.value();
  Snapshot get snapshot=>Snapshot(days:days,library:library,history:history,metrics:metrics,cardio:cardio,position:position,cycle:cycle,cycleCompleted:cycleCompleted,draft:draft);
  @override void initState(){super.initState();load();}
  void apply(Snapshot x){days..clear()..addAll(x.days);library..clear()..addAll(x.library);history..clear()..addAll(x.history);metrics..clear()..addAll(x.metrics);cardio..clear()..addAll(x.cardio);position=x.position;cycle=x.cycle;cycleCompleted=x.cycleCompleted;draft=x.draft;}
  Future<void> load() async {
    try{final raw=await LocalStore.read();if(raw!=null)apply(Snapshot.decode(raw));}
    catch(_){blocked=true;}
    if(mounted)setState(()=>loading=false);
  }
  void save(){
    if(blocked||loading)return;
    final raw=snapshot.encode();
    queue=queue.then((_)async{try{await LocalStore.write(raw);if(mounted&&saveError)setState(()=>saveError=false);}catch(_){if(mounted)setState(()=>saveError=true);}});
  }
  Future<void> backupSettings()async{
    await showModalBottomSheet<void>(context:context,builder:(ctx)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
      ListTile(title:const Text('Appearance'),leading:const Icon(Icons.contrast),onTap:(){Navigator.pop(ctx);widget.onSettings();}),
      ListTile(title:const Text('Copy JSON backup'),leading:const Icon(Icons.copy),onTap:()async{try{final raw=blocked?await LocalStore.read():snapshot.encode();if(raw==null)throw StateError('No backup');await Clipboard.setData(ClipboardData(text:raw));if(ctx.mounted)Navigator.pop(ctx);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Backup copied. Store it in a safe file.')));}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not copy backup')));}}),
      ListTile(title:const Text('Restore JSON backup'),leading:const Icon(Icons.restore),onTap:(){Navigator.pop(ctx);restore();}),
    ])));
  }
  Future<void> restore()async{
    final raw=await showDialog<String>(context:context,builder:(_)=>const RestoreDialog());
    if(raw==null||!mounted)return;
    try{
      final candidate=Snapshot.decode(raw);
      final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Replace local records?'),content:Text('Restore ${candidate.history.length} workouts and ${candidate.cardio.length} cardio entries. The previous local snapshot will be archived.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Restore'))]));
      if(ok!=true||!mounted)return;
      await queue;
      final previous=await LocalStore.read();
      if(previous!=null)await LocalStore.archive(previous);
      await LocalStore.write(candidate.encode());
      if(mounted)setState((){apply(candidate);blocked=false;saveError=false;});
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Restore failed. Existing records were not replaced in memory.')));}
  }
  final days=defaultRoutine();
  final library=defaultLibrary();
  final history=<WorkoutDraft>[];
  final metrics=<MetricLog>[];
  final cardio=<CardioLog>[];
  Future<void> openLog(String kind) async {await Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>LogScreen(metrics:metrics,cardio:cardio,initial:kind)));if(mounted){setState((){});save();}}
  void openAnalytics(String name){final Widget screen=switch(name){'History'=>HistoryScreen(history:history,cardio:cardio,metrics:metrics),'Records'=>RecordsScreen(history:history),_=>ProgressScreen(history:history,metrics:metrics,cardio:cardio)};Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>screen));}
  int position=0,cycle=1,cycleCompleted=0;
  RoutineDay get day=>days[position];
  double get progress=> (draft?.total??day.sets)==0?0:(draft?.completed??0)/(draft?.total??day.sets);
  void advance(){position++;if(position==days.length){position=0;cycle++;cycleCompleted=0;}draft=null;}
  Future<void> openRoutine() async {
    if(draft!=null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Finish the active workout before editing the routine.')));return;}
    await Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>RoutineScreen(days:days,library:library,position:position)));
    if(mounted){setState((){});save();}
  }
  Future<void> openWorkout() async {
    if(day.exercises.isEmpty){final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Complete recovery?'),content:const Text('Advance to your next training day.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Complete'))]));if(mounted&&ok==true){setState(advance);save();}return;}
    draft ??= day.start();
    save();
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => WorkoutScreen(draft:draft!,onChanged:save)));
    if(mounted){setState((){if(draft?.finished==true){history.add(draft!);cycleCompleted++;advance();}});save();}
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
    if(loading)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(blocked)return Scaffold(body:SafeArea(child:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Saved data could not be read. Writes are disabled to protect it.'),FilledButton(onPressed:backupSettings,child:const Text('Backup and restore'))])))));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    final activity=ActivityData(history,cardio,now);
    final weights=metrics.where((m)=>m.kind=='Body weight').toList()..sort((a,b)=>a.date.compareTo(b.date));
    final daily=List.generate(7,(i)=>activity.setsOn(DateTime(now.year,now.month,now.day-6+i)));
    final maxSets=daily.fold(1,(int a,int b)=>a>b?a:b);
    final cycleTotal=days.where((d)=>d.exercises.isNotEmpty).length;
    final cycleFraction=cycleTotal==0?0.0:(cycleCompleted/cycleTotal).clamp(0.0,1.0).toDouble();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const weekdays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return Scaffold(
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(padding: const EdgeInsets.fromLTRB(16,12,16,24), children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${weekdays[now.weekday-1]}, ${now.day} ${months[now.month-1]}', style: TextStyle(color: colors.onSurfaceVariant)),
              Text.rich(TextSpan(text:'repwise',children:[TextSpan(text:'.',style:TextStyle(color:colors.primary))]),style:theme.textTheme.headlineMedium),
            ])),
            IconButton(tooltip: 'Settings', onPressed: backupSettings, icon: const Icon(Icons.settings_outlined)),
          ]),
          const SizedBox(height: 20),
          Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(draft!=null?'IN PROGRESS':day.exercises.isEmpty?'RECOVERY':'NEXT WORKOUT', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 1))), Text('Cycle $cycle · Day ${position+1}/${days.length}', style: const TextStyle(fontSize: 11))]),
            const SizedBox(height: 8),
            Text(day.name, style: theme.textTheme.titleLarge),
            Text('${day.exercises.length} exercises · ${draft?.total??day.sets} working sets', style: TextStyle(color: colors.onSurfaceVariant)),
            const SizedBox(height: 20),
            Row(children: [
              SizedBox(width: 100, height: 100, child: Stack(alignment: Alignment.center, children: [
                for (final size in [100.0, 76.0, 52.0])
                  SizedBox.square(dimension: size, child: CircularProgressIndicator(value: size==100 ? progress : size==76 ? cycleFraction : activity.active/7, strokeWidth: 7, color:size==100?colors.primary:size==76?colors.tertiary:colors.secondary, backgroundColor: colors.outlineVariant, semanticsLabel:size==100?'Working sets':size==76?'Training cycle':'Active days')),
                Text('${(progress*100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
              ])),
              const SizedBox(width: 16),
              Expanded(child: Column(children: [
                ProgressMetric(label:'Working sets', value:'${draft?.completed??0}/${draft?.total??day.sets}', fraction:progress),
                SizedBox(height: 10),
                ProgressMetric(label:'Cycle', value:'$cycleCompleted/${days.where((d)=>d.exercises.isNotEmpty).length}',fraction:days.every((d)=>d.exercises.isEmpty)?0:(cycleCompleted/days.where((d)=>d.exercises.isNotEmpty).length).clamp(0.0,1.0).toDouble()),
                SizedBox(height: 10),
                ProgressMetric(label:'Active days', value:'${activity.active}/7',fraction:activity.active/7),
              ])),
            ]),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: openWorkout, icon: const Icon(Icons.play_arrow_rounded), label: Text(day.exercises.isEmpty?'Complete recovery':draft==null?'Start workout':'Resume workout'))),
          ])),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: MetricTile(title:'Body weight', value:weights.isEmpty?'— kg':'${number(weights.last.value)} kg', subtitle:'Log weigh-in', icon:Icons.monitor_weight_outlined, onTap: () => openLog('Body weight'))),
            const SizedBox(width: 12),
            Expanded(child: MetricTile(title:'Running', value:'${number(activity.running)} km', subtitle:'Last 7 days', icon:Icons.directions_run, onTap: () => openLog('Running'))),
          ]),
          const SizedBox(height: 12),
          Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text('Training activity', style: theme.textTheme.titleMedium)), Text('7 DAYS', style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant))]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child:Stat(value:'${activity.week.length}', label:'Workouts')), Expanded(child:Stat(value:'${activity.sets}', label:'Working sets')), Expanded(child:Stat(value:'${activity.active}/7', label:'Active days')),
            ]),
            const SizedBox(height: 20),
            Row(children: List.generate(7, (i) {
              final day = DateTime(now.year,now.month,now.day-6+i);
              return Expanded(child: Column(children: [
                Tooltip(message:'${daily[i]} working sets',child:Container(width:18,height:44,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:colors.outlineVariant.withOpacity(.45),borderRadius:BorderRadius.circular(5)),child:Align(alignment:Alignment.bottomCenter,child:FractionallySizedBox(heightFactor:daily[i]/maxSets,widthFactor:1,child:ColoredBox(color:colors.primary))))),
                const SizedBox(height: 6),
                Text(weekdays[day.weekday-1].substring(0,2), style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant)),
                Icon(Icons.circle,size:5,color:activity.cardioOn(day)?colors.primary:Colors.transparent),
              ]));
            })),
          ])),
          const SizedBox(height: 20),
          Text('Your training', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final item in <(String,IconData)>[('My routine',Icons.fitness_center),('History',Icons.history),('Progress',Icons.show_chart),('Records',Icons.emoji_events_outlined)])
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Material(
              color: colors.surface, borderRadius: BorderRadius.circular(12),
              child: ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), leading: Icon(item.$2,color: colors.primary), title: Text(item.$1), trailing: const Icon(Icons.chevron_right), onTap: item.$1=='My routine'?openRoutine:() => openAnalytics(item.$1)),
            )),
          const SizedBox(height: 8),
          Row(children:[Icon(saveError?Icons.error_outline:Icons.lock_outline,size:16,color:saveError?colors.error:colors.onSurfaceVariant),const SizedBox(width:8),Expanded(child:Text(saveError?'Local save failed. Copy a backup from Settings.':'Stored on this device · Copy regular backups from Settings.', style: TextStyle(fontSize: 12,color: saveError?colors.error:colors.onSurfaceVariant)))]),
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
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(RepwiseTheme.radius),border:Border.all(color:Theme.of(context).colorScheme.outlineVariant)),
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
    return Material(color: colors.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:colors.outlineVariant)),clipBehavior:Clip.antiAlias,child: InkWell(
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

class RestoreDialog extends StatefulWidget{
 const RestoreDialog({super.key});
 @override State<RestoreDialog> createState()=>_RestoreDialogState();
}
class _RestoreDialogState extends State<RestoreDialog>{
 final controller=TextEditingController();
 @override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AlertDialog(title:const Text('Restore Flutter backup'),content:TextField(controller:controller,maxLines:5,decoration:const InputDecoration(hintText:'Paste Repwise Flutter JSON')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(context,controller.text),child:const Text('Validate'))]);
}
