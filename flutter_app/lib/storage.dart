import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'workout.dart';
import 'routine.dart';
import 'analytics.dart';

class Snapshot {
 Snapshot({required this.days,required this.library,required this.history,required this.metrics,required this.cardio,required this.position,required this.cycle,required this.cycleCompleted,this.draft});
 final List<RoutineDay> days;
 final List<String> library;
 final List<WorkoutDraft> history;
 final List<MetricLog> metrics;
 final List<CardioLog> cardio;
 final int position,cycle,cycleCompleted;
 final WorkoutDraft? draft;
 String encode()=>jsonEncode({'format':'repwise-flutter-v1','days':days.map((d)=>{'name':d.name,'exercises':d.exercises.map((e)=>{'name':e.name,'sets':e.sets,'low':e.low,'high':e.high,'kg':e.kg}).toList()}).toList(),'library':library,'history':history.map(session).toList(),'metrics':metrics.map((m)=>{'date':m.date.toIso8601String(),'kind':m.kind,'value':m.value}).toList(),'cardio':cardio.map((c)=>{'date':c.date.toIso8601String(),'kind':c.kind,'km':c.km,'seconds':c.seconds}).toList(),'position':position,'cycle':cycle,'cycleCompleted':cycleCompleted,'draft':draft==null?null:session(draft!)});
 static Map<String,dynamic> session(WorkoutDraft w)=>{'name':w.name,'started':w.started.toIso8601String(),'finished':w.finished,'deadline':w.deadline?.toIso8601String(),'paused':w.paused,'exercises':w.exercises.map((e)=>{'name':e.name,'low':e.low,'high':e.high,'skipped':e.skipped,'sets':e.sets.map((s)=>{'kg':s.kg,'reps':s.reps,'warmup':s.warmup,'done':s.done}).toList()}).toList()};
 static String str(dynamic x){if(x is! String||x.trim().isEmpty||x.length>1000)throw const FormatException('Invalid name');return x;}
 static int integer(dynamic x,int min,int max){if(x is! int||x<min||x>max)throw const FormatException('Invalid integer');return x;}
 static double decimal(dynamic x,double min,double max){if(x is! num||!x.isFinite||x<min||x>max)throw const FormatException('Invalid number');return x.toDouble();}
 static List<dynamic> list(dynamic x,[int max=100000]){if(x is! List||x.length>max)throw const FormatException('Invalid list');return x;}
 static DateTime date(dynamic x)=>DateTime.parse(str(x)).toLocal();
 static WorkoutDraft readSession(dynamic w,bool finished){
 final exercises=list(w['exercises'],500).map((e){
 final lo=integer(e['low'],1,1000),hi=integer(e['high'],lo,1000);
 final rows=list(e['sets'],20).map((s)=>TrainingSet(decimal(s['kg'],0,1000),integer(s['reps'],1,1000),warmup:s['warmup'] as bool)..done=s['done'] as bool).toList();
 if(rows.isEmpty)throw const FormatException('Empty sets');
 return Exercise(str(e['name']),1,lo,hi,0)..sets.clear()..sets.addAll(rows)..skipped=e['skipped'] as bool;
 }).toList();
 if(exercises.isEmpty||w['finished']!=finished)throw const FormatException('Invalid session');
 return WorkoutDraft(str(w['name']),exercises,startedAt:date(w['started']))..finished=finished..paused=integer(w['paused'],0,600)..deadline=(w['deadline']==null?null:date(w['deadline']));
 }
 static Snapshot decode(String raw){
 if(raw.length>20000000)throw const FormatException('Backup too large');
 final x=jsonDecode(raw);
 if(x is! Map||x['format']!='repwise-flutter-v1')throw const FormatException('Unsupported backup format');
 final days=list(x['days'],500).map((d)=>RoutineDay(str(d['name']),list(d['exercises'],500).map((e){final lo=integer(e['low'],1,1000);return ExercisePlan(str(e['name']),integer(e['sets'],1,20),lo,integer(e['high'],lo,1000),decimal(e['kg'],0,1000));}).toList())).toList();
 if(days.isEmpty)throw const FormatException('Empty routine');
 final position=integer(x['position'],0,days.length-1);
 final draft=x['draft']==null?null:readSession(x['draft'],false);
 if(draft!=null&&(days[position].exercises.isEmpty||draft.name!=days[position].name))throw const FormatException('Draft does not match routine');
 final metrics=list(x['metrics']).map((m){final kind=str(m['kind']);return MetricLog(date(m['date']),kind,decimal(m['value'],kind=='Body weight'?20:1,300));}).toList();
 final cardio=list(x['cardio']).map((c){final kind=str(c['kind']);if(!['Running','Walking','Cycling','Other'].contains(kind))throw const FormatException('Invalid cardio type');return CardioLog(date(c['date']),kind,decimal(c['km'],0.0001,1000),integer(c['seconds'],1,86400));}).toList();
 return Snapshot(days:days,library:list(x['library']).map(str).toList(),history:list(x['history']).map((w)=>readSession(w,true)).toList(),metrics:metrics,cardio:cardio,position:position,cycle:integer(x['cycle'],1,1000000000),cycleCompleted:integer(x['cycleCompleted'],0,days.length),draft:draft);
 }
}
class LocalStore {
 static const key='repwise-flutter-v1';
 static final prefs=SharedPreferencesAsync();
 static Future<String?> read()=>prefs.getString(key);
 static Future<void> write(String raw)=>prefs.setString(key,raw);
 static Future<void> archive(String raw)=>prefs.setString('$key-before-restore',raw);
}
