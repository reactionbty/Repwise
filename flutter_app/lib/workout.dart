import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TrainingSet {
  TrainingSet(this.kg,this.reps,{this.warmup=false});
  double kg;
  int reps;
  final bool warmup;
  bool done=false;
}
class Exercise {
  Exercise(this.name,int count,this.low,this.high,double kg):
    sets=List.generate(count, (_) => TrainingSet(kg,low));
  final String name;
  final int low,high;
  final List<TrainingSet> sets;
  bool skipped=false;
}
class WorkoutDraft {
  WorkoutDraft(this.name,this.exercises,{DateTime? startedAt}):started=startedAt??DateTime.now();
  final String name;
  final List<Exercise> exercises;
  final DateTime started;
  DateTime? deadline;
  int paused=90;
  bool finished=false;
  int get total => exercises.expand((e)=>e.sets).where((s)=>!s.warmup).length;
  int get completed => exercises.where((e)=>!e.skipped).expand((e)=>e.sets).where((s)=>s.done&&!s.warmup).length;
  bool get ready => exercises.every((e)=>e.skipped||e.sets.where((s)=>!s.warmup).every((s)=>s.done));
  int get remaining => deadline==null?paused:((deadline!.difference(DateTime.now()).inMilliseconds/1000).ceil()).clamp(0,600).toInt();
  static WorkoutDraft initial()=>WorkoutDraft('Chest + Triceps',[
    Exercise('Dumbbell Floor Press',3,10,12,6),
    Exercise('Push-ups',2,8,12,0),
    Exercise('Overhead Triceps Extension',2,10,12,4),
    Exercise('Dumbbell Squeeze Press',2,12,12,4),
  ]);
}

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key,required this.draft,required this.onChanged});
  final WorkoutDraft draft;
  final VoidCallback onChanged;
  @override
  State<WorkoutScreen> createState()=>_WorkoutScreenState();
}
class _WorkoutScreenState extends State<WorkoutScreen> {
  @override
  void setState(VoidCallback fn){super.setState(fn);widget.onChanged();}
  int focus=0;
  late final Timer ticker;
  WorkoutDraft get draft=>widget.draft;
  Exercise get exercise=>draft.exercises[focus];
  String clock(int seconds)=>'${seconds~/60}:${(seconds%60).toString().padLeft(2,'0')}';
  @override
  void initState(){
    super.initState();
    final next=draft.exercises.indexWhere((e)=>!e.skipped&&e.sets.any((s)=>!s.done&&!s.warmup));
    focus=next<0?0:next;
    ticker=Timer.periodic(const Duration(milliseconds:500),(_){
      if(!mounted)return;
      super.setState((){
        if(draft.deadline!=null&&draft.remaining==0){
          draft.deadline=null;draft.paused=0;HapticFeedback.mediumImpact();widget.onChanged();
        }
      });
    });
  }
  @override
  void dispose(){ticker.cancel();super.dispose();}
  void toggleTimer()=>setState((){
    if(draft.deadline!=null){draft.paused=draft.remaining;draft.deadline=null;}
    else{if(draft.paused==0)draft.paused=90;draft.deadline=DateTime.now().add(Duration(seconds:draft.paused));}
  });
  void adjust(int amount)=>setState((){
    final value=(draft.remaining+amount).clamp(0,600).toInt();
    if(draft.deadline!=null&&value>0){draft.deadline=DateTime.now().add(Duration(seconds:value));}
    else{draft.deadline=null;draft.paused=value;}
  });
  Future<void> edit(TrainingSet s) async {
    final kg=TextEditingController(text:s.kg.toString());
    final reps=TextEditingController(text:s.reps.toString());
    final form=GlobalKey<FormState>();
    final result=await showDialog<(double,int)>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Edit set'),
      content:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(controller:kg,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Weight (kg)'),validator:(v){final n=double.tryParse(v??'');return n==null||!n.isFinite||n<0||n>1000?'Enter 0–1000 kg':null;}),
        const SizedBox(height:12),
        TextFormField(controller:reps,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Reps'),validator:(v){final n=int.tryParse(v??'');return n==null||n<1||n>1000?'Enter 1–1000 reps':null;}),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(ctx,(double.parse(kg.text),int.parse(reps.text)));},child:const Text('Save'))],
    ));
    kg.dispose();reps.dispose();
    if(mounted&&result!=null)setState((){s.kg=result.$1;s.reps=result.$2;});
  }
  void complete(TrainingSet s)=>setState((){
    s.done=!s.done;
    if(s.done){HapticFeedback.selectionClick();draft.deadline=DateTime.now().add(const Duration(seconds:90));draft.paused=90;}
  });
  Future<void> finish()async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Finish workout?'),content:Text('${draft.completed} of ${draft.total} working sets completed. Incomplete sets will not count toward your records.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Continue')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Finish'))]));
    if(mounted&&yes==true){draft.finished=true;draft.deadline=null;Navigator.pop(context);}
  }
  @override
  Widget build(BuildContext context){
    final c=Theme.of(context).colorScheme;
    final t=Theme.of(context).textTheme;
    return Scaffold(appBar:AppBar(title:Text(draft.name),actions:[TextButton(onPressed:draft.completed>0?finish:null,child:const Text('Finish'))]),
      body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('${draft.completed}/${draft.total} working sets'),Text(clock(DateTime.now().difference(draft.started).inSeconds),style:t.titleMedium)]),
        const SizedBox(height:8),
        LinearProgressIndicator(value:draft.total==0?0:draft.completed/draft.total,minHeight:6,borderRadius:BorderRadius.circular(8)),
        const SizedBox(height:20),
        SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:List.generate(draft.exercises.length,(i)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text('${i+1}'),avatar:draft.exercises[i].skipped?const Icon(Icons.remove,size:16):draft.exercises[i].sets.where((s)=>!s.warmup).every((s)=>s.done)?const Icon(Icons.check,size:16):null,selected:i==focus,onSelected:(_)=>setState(()=>focus=i)))))),
        const SizedBox(height:16),
        Text('EXERCISE ${focus+1} OF ${draft.exercises.length}',style:TextStyle(color:c.primary,fontSize:11,fontWeight:FontWeight.w700,letterSpacing:1)),
        const SizedBox(height:6),
        Text(exercise.name,style:t.headlineSmall),
        Text('${exercise.low}–${exercise.high} reps · 90s rest',style:TextStyle(color:c.onSurfaceVariant)),
        const SizedBox(height:16),
        if(exercise.skipped)const Text('Exercise skipped') else ...[
          const Row(children:[SizedBox(width:40,child:Text('SET')),Expanded(child:Text('KG',textAlign:TextAlign.center)),Expanded(child:Text('REPS',textAlign:TextAlign.center)),SizedBox(width:48,child:Text('DONE',textAlign:TextAlign.center))]),
          const SizedBox(height:8),
          for(final (i,s) in exercise.sets.indexed)
            Padding(padding:const EdgeInsets.only(bottom:8),child:AnimatedContainer(duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:180),padding:const EdgeInsets.all(6),decoration:BoxDecoration(color:s.done?c.primaryContainer:c.surface,borderRadius:BorderRadius.circular(12),border:Border.all(color:s.done?c.primary:c.outlineVariant)),child:Row(children:[
              SizedBox(width:34,child:Text(s.warmup?'W':'${exercise.sets.take(i+1).where((x)=>!x.warmup).length}',textAlign:TextAlign.center)),
              Expanded(child:TextButton(onPressed:s.done?null:()=>edit(s),child:Text(s.kg.toStringAsFixed(s.kg%1==0?0:1),style:s.done?TextStyle(color:c.onPrimaryContainer):null))),
              Expanded(child:TextButton(onPressed:s.done?null:()=>edit(s),child:Text('${s.reps}',style:s.done?TextStyle(color:c.onPrimaryContainer):null))),
              IconButton.filledTonal(tooltip:s.done?'Undo set':'Complete set',onPressed:()=>complete(s),icon:Icon(s.done?Icons.check_circle:Icons.radio_button_unchecked,color:s.done?c.primary:null)),
            ]))),
          Wrap(spacing:8,runSpacing:8,children:[
            OutlinedButton(onPressed:exercise.sets.length>=20?null:()=>setState(()=>exercise.sets.add(TrainingSet(exercise.sets.last.kg,exercise.low))),child:const Text('+ Set')),
            OutlinedButton(onPressed:exercise.sets.length>=20?null:()=>setState(()=>exercise.sets.insert(0,TrainingSet(0,exercise.low,warmup:true))),child:const Text('+ Warm-up')),
            TextButton(onPressed:exercise.sets.length<=1||exercise.sets.last.done?null:()=>setState(()=>exercise.sets.removeLast()),child:const Text('Remove last')),
          ]),
        ],
        TextButton(onPressed:()=>setState(()=>exercise.skipped=!exercise.skipped),child:Text(exercise.skipped?'Restore exercise':'Skip exercise')),
        const SizedBox(height:12),
        Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:c.surface,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('REST TIMER',style:TextStyle(color:c.onSurfaceVariant,fontSize:11,letterSpacing:1)),
          Text(clock(draft.remaining),style:t.headlineMedium),
          const SizedBox(height:8),
          LinearProgressIndicator(value:(draft.remaining/90).clamp(0.0,1.0).toDouble(),minHeight:5,semanticsLabel:'Rest time remaining'),
          const SizedBox(height:8),
          Wrap(spacing:8,children:[
            OutlinedButton(onPressed:()=>adjust(-15),child:const Text('−15')),
            FilledButton(onPressed:toggleTimer,child:Text(draft.deadline!=null?'Pause':'Start')),
            OutlinedButton(onPressed:()=>adjust(15),child:const Text('+15')),
            TextButton(onPressed:()=>setState((){draft.deadline=null;draft.paused=0;}),child:const Text('Skip')),
          ]),
        ])),
        const SizedBox(height:16),
        Row(children:[Expanded(child:OutlinedButton(onPressed:focus>0?()=>setState(()=>focus--):null,child:const Text('Previous'))),const SizedBox(width:12),Expanded(child:FilledButton(onPressed:focus<draft.exercises.length-1?()=>setState(()=>focus++):draft.completed>0?finish:null,child:Text(focus<draft.exercises.length-1?'Next':'Finish')))]),
        const SizedBox(height:8),
        const Text('Back returns to your draft. Draft changes are saved locally.',style:TextStyle(fontSize:12)),
      ])),
    );
  }
}
