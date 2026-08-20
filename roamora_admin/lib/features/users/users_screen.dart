import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/admin_ui.dart';

class UsersScreen extends StatefulWidget{const UsersScreen({super.key});@override State<UsersScreen> createState()=>_UsersScreenState();}
class _UsersScreenState extends State<UsersScreen>{
  final search=TextEditingController();String role='all';
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Column(children:[
    const PageHeader(title:'Community users',subtitle:'Search, inspect and moderate Traveler and Local accounts.'),
    const SizedBox(height:18),
    Row(children:[Expanded(child:TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Search name, email or city',prefixIcon:Icon(Icons.search_rounded)))),const SizedBox(width:12),DropdownButton<String>(value:role,items:const ['all','traveler','local'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>setState(()=>role=v!))]),
    const SizedBox(height:16),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('users').limit(250).snapshots(),builder:(c,s){
      if(!s.hasData)return const LoadingView();
      final q=search.text.trim().toLowerCase();
      final docs=s.data!.docs.where((d){final x=d.data();final hay='${x['displayName']} ${x['email']} ${x['city']}'.toLowerCase();return (role=='all'||x['role']==role)&&(q.isEmpty||hay.contains(q));}).toList();
      if(docs.isEmpty)return const EmptyState(icon:Icons.people_outline,title:'No users found',subtitle:'Try a different search or role filter.');
      return ListView.separated(itemCount:docs.length,separatorBuilder:(_,__)=>const SizedBox(height:9),itemBuilder:(_,i){final d=docs[i],x=d.data();final suspended=x['suspended']==true;return Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(17),border:Border.all(color:AppColors.border)),child:Row(children:[
        const CircleAvatar(backgroundColor:AppColors.softOrange,child:Icon(Icons.person_outline,color:AppColors.primary)),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((x['displayName']??x['email']??'User').toString(),style:const TextStyle(fontWeight:FontWeight.w900)),Text('${x['email']??'—'} · ${x['role']??'user'} · ${x['city']??'—'}',style:const TextStyle(color:AppColors.textSecondary,fontSize:12))])),
        StatusPill(suspended?'Suspended':(x['verificationStatus']??'active').toString()),const SizedBox(width:8),
        PopupMenuButton<String>(onSelected:(v)=>_action(d.id,v,suspended),itemBuilder:(_)=>[PopupMenuItem(value:'suspend',child:Text(suspended?'Restore account':'Suspend account')),const PopupMenuItem(value:'delete',child:Text('Flag for deletion'))])
      ]));});
    }))
  ]));
  Future<void> _action(String id,String action,bool suspended)async{
    if(action=='suspend')await FirebaseFirestore.instance.collection('users').doc(id).update({'suspended':!suspended,'moderatedAt':FieldValue.serverTimestamp()});
    if(action=='delete')await FirebaseFirestore.instance.collection('users').doc(id).update({'deletionRequestedByAdmin':true,'moderatedAt':FieldValue.serverTimestamp()});
  }
}
