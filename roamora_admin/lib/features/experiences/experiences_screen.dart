import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/admin_ui.dart';

class ExperiencesScreen extends StatelessWidget{const ExperiencesScreen({super.key});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Column(children:[
    const PageHeader(title:'Experience marketplace',subtitle:'Moderate guide experiences, publishing status and marketplace quality.'),
    const SizedBox(height:20),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('experiences').limit(200).snapshots(),builder:(c,s){
      if(!s.hasData)return const LoadingView();if(s.data!.docs.isEmpty)return const EmptyState(icon:Icons.explore_outlined,title:'No experiences yet',subtitle:'Guide-created experiences will appear here.');
      return ListView.separated(itemCount:s.data!.docs.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(_,i){final d=s.data!.docs[i],x=d.data();final status=(x['status']??'pending').toString();return Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppColors.border)),child:Row(children:[
        Container(width:54,height:54,decoration:BoxDecoration(color:AppColors.softOrange,borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.local_activity_outlined,color:AppColors.primary)),const SizedBox(width:14),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((x['title']??'Untitled experience').toString(),style:const TextStyle(fontWeight:FontWeight.w900)),const SizedBox(height:4),Text('${x['city']??'—'} · \$${x['price']??0} · Host ${x['hostName']??x['hostId']??'—'}',style:const TextStyle(color:AppColors.textSecondary,fontSize:12))])),
        StatusPill(status),const SizedBox(width:8),
        PopupMenuButton<String>(onSelected:(v)=>FirebaseFirestore.instance.collection('experiences').doc(d.id).update({'status':v,'moderatedAt':FieldValue.serverTimestamp()}),itemBuilder:(_)=>const [PopupMenuItem(value:'approved',child:Text('Approve')),PopupMenuItem(value:'rejected',child:Text('Reject')),PopupMenuItem(value:'paused',child:Text('Pause listing'))])
      ]));});
    }))
  ]));
}
