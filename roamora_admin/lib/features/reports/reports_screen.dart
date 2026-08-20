import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/admin_ui.dart';

class ReportsScreen extends StatelessWidget{const ReportsScreen({super.key});
 @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Column(children:[
  const PageHeader(title:'Reports & safety',subtitle:'Triage community reports and document moderation outcomes.'),
  const SizedBox(height:20),
  Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('reports').limit(200).snapshots(),builder:(c,s){
   if(!s.hasData)return const LoadingView();if(s.data!.docs.isEmpty)return const EmptyState(icon:Icons.gpp_good_outlined,title:'No safety reports',subtitle:'User reports and marketplace safety cases will appear here.');
   return ListView.separated(itemCount:s.data!.docs.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(_,i){final d=s.data!.docs[i],x=d.data(),status=(x['status']??'open').toString();return Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppColors.border)),child:Row(children:[
    Container(width:44,height:44,decoration:BoxDecoration(color:AppColors.errorSoft,borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.flag_outlined,color:AppColors.error)),const SizedBox(width:13),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((x['reason']??'Community report').toString(),style:const TextStyle(fontWeight:FontWeight.w900)),Text('Target: ${x['targetUserId']??x['targetId']??'—'} · Reporter: ${x['reporterId']??'—'}',style:const TextStyle(color:AppColors.textSecondary,fontSize:12))])),
    StatusPill(status),const SizedBox(width:8),
    PopupMenuButton<String>(onSelected:(v)=>FirebaseFirestore.instance.collection('reports').doc(d.id).update({'status':v,'reviewedAt':FieldValue.serverTimestamp()}),itemBuilder:(_)=>const [PopupMenuItem(value:'review',child:Text('Mark in review')),PopupMenuItem(value:'resolved',child:Text('Resolve')),PopupMenuItem(value:'dismissed',child:Text('Dismiss'))])
   ]));});
  }))
 ]));
}
