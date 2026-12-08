import 'package:flutter/material.dart';
import 'workout.dart';

class ExercisePlan {
  const ExercisePlan(this.name,this.sets,this.low,this.high,this.kg);
  final String name;
  final int sets,low,high;
  final double kg;
  Exercise build()=>Exercise(name,sets,low,high,kg);
}
class RoutineDay {
  RoutineDay(this.name,this.exercises);
  String name;
  final List<ExercisePlan> exercises;
  int get sets=>exercises.fold(0,(n,e)=>n+e.sets);
  WorkoutDraft start()=>WorkoutDraft(name,exercises.map((e)=>e.build()).toList());
}
List<RoutineDay> defaultRoutine()=>[
 RoutineDay('Chest + Triceps',[const ExercisePlan('Dumbbell Floor Press',3,10,12,6),const ExercisePlan('Push-ups',2,8,12,0),const ExercisePlan('Overhead Triceps Extension',2,10,12,4),const ExercisePlan('Dumbbell Squeeze Press',2,12,12,4)]),
 RoutineDay('Back + Biceps',[const ExercisePlan('One-Arm Dumbbell Row',3,10,10,6),const ExercisePlan('Bent-over Dumbbell Row',2,12,12,4),const ExercisePlan('Dumbbell Bicep Curl',3,10,12,4),const ExercisePlan('Hammer Curl',2,12,12,4)]),
 RoutineDay('Legs + Core',[const ExercisePlan('Goblet Squat',3,10,12,10),const ExercisePlan('Dumbbell Romanian Deadlift',2,10,12,6),const ExercisePlan('Standing Calf Raises',2,15,15,0),const ExercisePlan('Dead Bug',2,10,10,0)]),
 RoutineDay('Shoulders + Forearms',[const ExercisePlan('Dumbbell Shoulder Press',3,10,10,4),const ExercisePlan('Dumbbell Lateral Raise',2,12,12,4),const ExercisePlan('Wrist Curl',2,15,15,4),const ExercisePlan('Reverse Wrist Curl',2,15,15,4)]),
 RoutineDay('Recovery',[]),
];
List<String> defaultLibrary()=>{...defaultRoutine().expand((d)=>d.exercises.map((e)=>e.name)), 'Incline Push-up','Bodyweight Squat','Glute Bridge','Reverse Lunge','Plank','Side Plank','Bird Dog','Dumbbell Reverse Fly','Dumbbell Triceps Kickback','Dumbbell Split Squat','Dumbbell Shrug','Dumbbell Front Raise'}.toList()..sort();

class RoutineScreen extends StatefulWidget {
 const RoutineScreen({super.key,required this.days,required this.library,required this.position});
 final List<RoutineDay> days;
 final List<String> library;
 final int position;
 @override State<RoutineScreen> createState()=>_RoutineScreenState();
}
class _RoutineScreenState extends State<RoutineScreen>{
 Future<void> edit(RoutineDay day,{ExercisePlan? old}) async {
   final result=await Navigator.push<ExercisePlan>(context,MaterialPageRoute(builder:(_)=>PlanEditor(library:widget.library,initial:old)));
   if(!mounted||result==null)return;
   setState((){if(old==null){day.exercises.add(result);}else{day.exercises[day.exercises.indexOf(old)]=result;}});
 }
 @override Widget build(BuildContext context)=>Scaffold(
 appBar:AppBar(title:const Text('My routine'),actions:[IconButton(tooltip:'Exercise library',icon:const Icon(Icons.search),onPressed:()async{await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>LibraryScreen(library:widget.library)));if(mounted)setState((){});})]),
 body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
 Text('Training split',style:Theme.of(context).textTheme.headlineSmall),
 const SizedBox(height:4),const Text('Edit exercises and targets for each day. An empty day is a recovery day.'),
 const SizedBox(height:16),
 for(final (i,day) in widget.days.indexed)
 Card(elevation:0,child:ExpansionTile(key:PageStorageKey(i),initiallyExpanded:i==widget.position,
 leading:Icon(day.exercises.isEmpty?Icons.bedtime_outlined:Icons.fitness_center,color:Theme.of(context).colorScheme.primary),title:Text(day.name),subtitle:Text('Day ${i+1} · ${day.exercises.length} exercises · ${day.sets} sets'),
 children:[
 for(final e in day.exercises)
 ListTile(title:Text(e.name),subtitle:Text('${e.sets} sets · ${e.low}–${e.high} reps · ${e.kg} kg'),onTap:()=>edit(day,old:e),trailing:IconButton(tooltip:'Remove ${e.name}',icon:const Icon(Icons.remove_circle_outline),onPressed:()async{final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Remove exercise?'),content:Text(e.name),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Remove'))]));if(mounted&&ok==true)setState(()=>day.exercises.remove(e));})),
 ListTile(leading:const Icon(Icons.add),title:const Text('Add exercise'),onTap:()=>edit(day)),
 ])),
 ])));
}
class LibraryScreen extends StatefulWidget{
 const LibraryScreen({super.key,required this.library});
 final List<String> library;
 @override State<LibraryScreen> createState()=>_LibraryScreenState();
}
class _LibraryScreenState extends State<LibraryScreen>{
 String query='';
 @override Widget build(BuildContext context){
 final filtered=widget.library.where((n)=>n.toLowerCase().contains(query.toLowerCase())).toList();
 return Scaffold(appBar:AppBar(title:const Text('Exercise library')),body:SafeArea(child:Column(children:[
 Padding(padding:const EdgeInsets.all(16),child:TextField(onChanged:(v)=>setState(()=>query=v.trim()),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search exercises'))),
 Expanded(child:ListView(children:[
 if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Column(children:[Icon(Icons.search_off,size:40),SizedBox(height:12),Text('No matching exercises'),Text('Try another name or create a custom exercise.',textAlign:TextAlign.center)])),
 for(final name in filtered)ListTile(leading:Icon(Icons.fitness_center,color:Theme.of(context).colorScheme.primary),title:Text(name),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.pop(context,name)),
 if(query.isNotEmpty&&!widget.library.any((n)=>n.toLowerCase()==query.toLowerCase()))ListTile(leading:const Icon(Icons.add_circle_outline),title:Text('Create “$query”'),onTap:(){widget.library.add(query);widget.library.sort();Navigator.pop(context,query);}),
 ])),
 ])));
 }
}
class PlanEditor extends StatefulWidget{
 const PlanEditor({super.key,required this.library,this.initial});
 final List<String> library;
 final ExercisePlan? initial;
 @override State<PlanEditor> createState()=>_PlanEditorState();
}
class _PlanEditorState extends State<PlanEditor>{
 final form=GlobalKey<FormState>();
 late String? name=widget.initial?.name;
 late final sets=TextEditingController(text:'${widget.initial?.sets??3}');
 late final low=TextEditingController(text:'${widget.initial?.low??10}');
 late final high=TextEditingController(text:'${widget.initial?.high??12}');
 late final kg=TextEditingController(text:'${widget.initial?.kg??0}');
 @override void dispose(){sets.dispose();low.dispose();high.dispose();kg.dispose();super.dispose();}
 Widget number(String label,TextEditingController controller,int min,int max)=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(controller:controller,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:label),validator:(v){final n=int.tryParse(v??'');return n==null||n<min||n>max?'Enter $min–$max':null;}));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.initial==null?'Add exercise':'Edit exercise')),body:SafeArea(child:Form(key:form,child:ListView(padding:const EdgeInsets.all(16),children:[
 OutlinedButton.icon(icon:const Icon(Icons.search),label:Text(name??'Choose exercise'),onPressed:()async{final n=await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>LibraryScreen(library:widget.library)));if(mounted&&n!=null)setState(()=>name=n);}),
 const SizedBox(height:20),number('Working sets',sets,1,20),number('Minimum reps',low,1,1000),number('Maximum reps',high,int.tryParse(low.text)??1,1000),
 TextFormField(controller:kg,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Starting weight (kg)'),validator:(v){final n=double.tryParse(v??'');return n==null||!n.isFinite||n<0||n>1000?'Enter 0–1000 kg':null;}),
 const SizedBox(height:20),FilledButton(onPressed:(){if(name==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Choose an exercise first')));return;}if(form.currentState!.validate()&&int.parse(high.text)>=int.parse(low.text)){Navigator.pop(context,ExercisePlan(name!,int.parse(sets.text),int.parse(low.text),int.parse(high.text),double.parse(kg.text)));}else if(int.tryParse(high.text)!=null&&int.tryParse(low.text)!=null&&int.parse(high.text)<int.parse(low.text)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Maximum reps must be at least minimum reps')));}},child:const Text('Save exercise')),
 ]))));
}
