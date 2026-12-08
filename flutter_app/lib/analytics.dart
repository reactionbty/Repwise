import 'package:flutter/material.dart';
import 'workout.dart';

DateTime dateOnly(DateTime d)=>DateTime(d.year,d.month,d.day);
String dateLabel(DateTime d)=>'${d.day}/${d.month}/${d.year}';
String number(double n)=>n.toStringAsFixed(1);
class MetricLog {
 const MetricLog(this.date,this.kind,this.value);
 final DateTime date;
 final String kind;
 final double value;
}
class CardioLog {
 const CardioLog(this.date,this.kind,this.km,this.seconds);
 final DateTime date;
 final String kind;
 final double km;
 final int seconds;
 String get pace {final s=(seconds/km).round();return '${s~/60}:${(s%60).toString().padLeft(2,'0')} /km';}
}
Iterable<TrainingSet> counted(WorkoutDraft w)=>w.exercises.where((e)=>!e.skipped).expand((e)=>e.sets).where((s)=>s.done&&!s.warmup);
double volume(WorkoutDraft w)=>counted(w).fold(0.0,(n,s)=>n+s.kg*s.reps);
class ActivityData {
 ActivityData(this.history,this.cardio,this.today);
 final List<WorkoutDraft> history;
 final List<CardioLog> cardio;
 final DateTime today;
 DateTime get start=>DateTime(today.year,today.month,today.day-6);
 bool within(DateTime d)=>!dateOnly(d).isBefore(start)&&!dateOnly(d).isAfter(dateOnly(today));
 List<WorkoutDraft> get week=>history.where((w)=>within(w.started)).toList();
 int get sets=>week.fold(0,(n,w)=>n+w.completed);
 int get active=>{...week.map((w)=>dateOnly(w.started)),...cardio.where((c)=>within(c.date)).map((c)=>dateOnly(c.date))}.length;
 double get running=>cardio.where((c)=>c.kind=='Running'&&within(c.date)).fold(0.0,(n,c)=>n+c.km);
 int setsOn(DateTime d)=>week.where((w)=>dateOnly(w.started)==dateOnly(d)).fold(0,(n,w)=>n+w.completed);
 bool cardioOn(DateTime d)=>cardio.any((c)=>dateOnly(c.date)==dateOnly(d));
}

class LogScreen extends StatefulWidget {
 const LogScreen({super.key,required this.metrics,required this.cardio,required this.initial});
 final List<MetricLog> metrics;
 final List<CardioLog> cardio;
 final String initial;
 @override State<LogScreen> createState()=>_LogScreenState();
}
class _LogScreenState extends State<LogScreen>{
 late String kind=widget.initial;
 DateTime date=dateOnly(DateTime.now());
 final value=TextEditingController(),duration=TextEditingController();
 final form=GlobalKey<FormState>();
 bool get isCardio=>['Running','Walking','Cycling','Other'].contains(kind);
 bool get isWeight=>kind=='Body weight';
 @override void dispose(){value.dispose();duration.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Log activity')),body:SafeArea(child:Form(key:form,child:ListView(padding:const EdgeInsets.all(16),children:[
 DropdownButtonFormField<String>(value:kind,decoration:const InputDecoration(labelText:'Activity'),items:[for(final k in ['Body weight','Waist','Chest','Hips','Arm','Thigh','Running','Walking','Cycling','Other'])DropdownMenuItem(value:k,child:Text(k))],onChanged:(v)=>setState((){kind=v!;value.clear();duration.clear();})),
 const SizedBox(height:12),
 OutlinedButton.icon(icon:const Icon(Icons.calendar_today),label:Text(dateLabel(date)),onPressed:()async{final d=await showDatePicker(context:context,initialDate:date,firstDate:DateTime(2000),lastDate:DateTime.now());if(mounted&&d!=null)setState(()=>date=d);}),
 const SizedBox(height:12),
 TextFormField(controller:value,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:isCardio?'Distance (km)':isWeight?'Weight (kg)':'Measurement (cm)'),validator:(v){final n=double.tryParse(v??'');final min=isCardio ? 0.0001 : isWeight ? 20 : 1;final max=isCardio?1000:300;return n==null||!n.isFinite||n<min||n>max?'Enter $min–$max':null;}),
 if(isCardio)...[const SizedBox(height:12),TextFormField(controller:duration,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Duration (minutes)'),validator:(v){final n=double.tryParse(v??'');return n==null||!n.isFinite||n<1/60||n>1440?'Enter a valid duration':null;})],
 const SizedBox(height:20),
 FilledButton(onPressed:(){if(!form.currentState!.validate())return;final n=double.parse(value.text);if(isCardio){widget.cardio.add(CardioLog(date,kind,n,(double.parse(duration.text)*60).round()));}else{widget.metrics.add(MetricLog(date,kind,n));}Navigator.pop(context);},child:const Text('Save entry')),
 ]))));
}

class HistoryScreen extends StatelessWidget{
 const HistoryScreen({super.key,required this.history,required this.cardio,required this.metrics});
 final List<WorkoutDraft> history;
 final List<CardioLog> cardio;
 final List<MetricLog> metrics;
 @override Widget build(BuildContext context)=>DefaultTabController(length:3,child:Scaffold(appBar:AppBar(title:const Text('History'),bottom:const TabBar(tabs:[Tab(text:'Workouts'),Tab(text:'Cardio'),Tab(text:'Body')])),body:TabBarView(children:[
 ListView(padding:const EdgeInsets.all(16),children:[
 if(history.isEmpty)const EmptyHistory(icon:Icons.fitness_center,title:'No completed workouts yet',description:'Finish a workout to see your training history here.'),
 for(final w in history.reversed)Card(child:ExpansionTile(title:Text(w.name),subtitle:Text('${dateLabel(w.started)} · ${w.completed} sets · ${number(volume(w))} kg volume'),children:[
 for(final e in w.exercises)ListTile(title:Text(e.name),subtitle:Text(e.skipped?'Skipped':e.sets.where((s)=>s.done).map((s)=>'${s.warmup?'Warm-up: ':''}${number(s.kg)} kg × ${s.reps}').join('  ·  '))),
 ])),
 ]),
 ListView(children:[if(cardio.isEmpty)const EmptyHistory(icon:Icons.directions_run,title:'No cardio logged yet',description:'Log a run, walk or ride from the dashboard.'),for(final c in (cardio.toList()..sort((a,b)=>b.date.compareTo(a.date))))ListTile(leading:const Icon(Icons.directions_run),title:Text('${c.kind} · ${number(c.km)} km'),subtitle:Text('${dateLabel(c.date)} · ${c.pace}'))]),
 ListView(children:[if(metrics.isEmpty)const EmptyHistory(icon:Icons.monitor_weight_outlined,title:'No body measurements yet',description:'Log your first measurement from the dashboard.'),for(final m in (metrics.toList()..sort((a,b)=>b.date.compareTo(a.date))))ListTile(title:Text(m.kind),subtitle:Text(dateLabel(m.date)),trailing:Text('${number(m.value)} ${m.kind=='Body weight'?'kg':'cm'}'))]),
 ])));
}
class RecordsScreen extends StatelessWidget{
 const RecordsScreen({super.key,required this.history});
 final List<WorkoutDraft> history;
 @override Widget build(BuildContext context){
 final best=<String,TrainingSet>{};
 for(final w in history){for(final e in w.exercises.where((e)=>!e.skipped)){for(final s in e.sets.where((s)=>s.done&&!s.warmup)){final prev=best[e.name];if(prev==null||s.kg>prev.kg||(s.kg==prev.kg&&s.reps>prev.reps))best[e.name]=s;}}}
 return Scaffold(appBar:AppBar(title:const Text('Personal records')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Heaviest completed working set per exercise; ties use higher reps.'),
 if(best.isEmpty)const EmptyHistory(icon:Icons.emoji_events_outlined,title:'No records yet',description:'Complete working sets to establish your personal records.'),
 for(final name in (best.keys.toList()..sort()))Card(child:ListTile(leading:const Icon(Icons.emoji_events_outlined),title:Text(name),subtitle:const Text('Best logged set'),trailing:Text('${number(best[name]!.kg)} kg × ${best[name]!.reps}'))),
 ]));
 }
}
class ProgressScreen extends StatelessWidget{
 const ProgressScreen({super.key,required this.history,required this.metrics,required this.cardio});
 final List<WorkoutDraft> history;
 final List<MetricLog> metrics;
 final List<CardioLog> cardio;
 @override Widget build(BuildContext context){
 final data=ActivityData(history,cardio,DateTime.now());
 final weights=metrics.where((m)=>m.kind=='Body weight').toList()..sort((a,b)=>a.date.compareTo(b.date));
 final runs=cardio.where((c)=>c.kind=='Running').toList();
 return Scaffold(appBar:AppBar(title:const Text('Progress')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text('Last 7 days',style:Theme.of(context).textTheme.titleLarge),
 Card(child:Column(children:[ListTile(title:const Text('Workouts'),trailing:Text('${data.week.length}')),ListTile(title:const Text('Working sets'),trailing:Text('${data.sets}')),ListTile(title:const Text('Training volume'),trailing:Text('${number(data.week.fold(0.0,(n,w)=>n+volume(w)))} kg')),ListTile(title:const Text('Running distance'),trailing:Text('${number(data.running)} km'))])),
 const SizedBox(height:16),Text('Body weight',style:Theme.of(context).textTheme.titleLarge),
 if(weights.isEmpty)const ListTile(title:Text('Log your first weigh-in')) else ...[
 ListTile(title:const Text('Latest weight'),trailing:Text('${number(weights.last.value)} kg')),
 if(weights.length>1)ListTile(title:const Text('Change since first entry'),trailing:Text('${number(weights.last.value-weights.first.value)} kg')),
 for(final m in weights.reversed.take(10))ListTile(dense:true,title:Text(dateLabel(m.date)),trailing:Text('${number(m.value)} kg')),
 ],
 const SizedBox(height:16),Text('Running',style:Theme.of(context).textTheme.titleLarge),
 ListTile(title:const Text('Total distance'),trailing:Text('${number(runs.fold(0.0,(n,r)=>n+r.km))} km')),
 if(runs.isNotEmpty)ListTile(title:const Text('Longest run'),trailing:Text('${number(runs.map((r)=>r.km).reduce((a,b)=>a>b?a:b))} km')),
 ]));
 }
}

class EmptyHistory extends StatelessWidget {
 const EmptyHistory({super.key,required this.icon,required this.title,required this.description});
 final IconData icon;
 final String title,description;
 @override Widget build(BuildContext context){
 final theme=Theme.of(context);
 return Padding(padding:const EdgeInsets.symmetric(horizontal:24,vertical:40),child:Column(children:[
 Icon(icon,size:44,color:theme.colorScheme.primary),
 const SizedBox(height:16),Text(title,style:theme.textTheme.titleMedium,textAlign:TextAlign.center),
 const SizedBox(height:8),Text(description,style:TextStyle(color:theme.colorScheme.onSurfaceVariant),textAlign:TextAlign.center),
 ]));
 }
}
