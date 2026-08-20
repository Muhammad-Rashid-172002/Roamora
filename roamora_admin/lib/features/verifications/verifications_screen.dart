import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/firestore_x.dart';
import '../../core/widgets/admin_ui.dart';

class VerificationsScreen extends StatefulWidget { const VerificationsScreen({super.key}); @override State<VerificationsScreen> createState()=>_VerificationsScreenState(); }
class _VerificationsScreenState extends State<VerificationsScreen>{
  String filter='pending';
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Column(children:[
    PageHeader(title:'Identity verification',subtitle:'Review National ID and live-selfie submissions before community access.',trailing:DropdownButton<String>(value:filter,items:const ['pending','approved','rejected'].map((e)=>DropdownMenuItem(value:e,child:Text(e[0].toUpperCase()+e.substring(1)))).toList(),onChanged:(v)=>setState(()=>filter=v!))),
    const SizedBox(height:22),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
      stream:FirebaseFirestore.instance.collection('users').where('verificationStatus',isEqualTo:filter).snapshots(),
      builder:(c,s){
        if(!s.hasData)return const LoadingView();
        if(s.data!.docs.isEmpty)return EmptyState(icon:Icons.fact_check_outlined,title:'No $filter verifications',subtitle:'Verification submissions with this status will appear here.');
        return ListView.separated(itemCount:s.data!.docs.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(_,i){
          final d=s.data!.docs[i],x=d.data();
          return Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppColors.border)),child:Row(children:[
            CircleAvatar(radius:24,backgroundColor:AppColors.softOrange,child:const Icon(Icons.person_outline_rounded,color:AppColors.primary)),
            const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text((x['displayName']??x['email']??'Roamora user').toString(),style:const TextStyle(fontWeight:FontWeight.w900)),
              const SizedBox(height:4),Text('${x['role']??'user'} · ${x['city']??'—'}, ${x['country']??'—'} · Submitted ${formatDate(d.date('verificationSubmittedAt'))}',style:const TextStyle(color:AppColors.textSecondary,fontSize:12))
            ])),StatusPill(filter),const SizedBox(width:10),
            FilledButton.tonal(onPressed:()=>showDialog(context:context,builder:(_)=>VerificationDialog(id:d.id,data:x)),child:const Text('Review'))
          ]));
        });
      }
    ))
  ]));
}

class VerificationDialog extends StatefulWidget{
  const VerificationDialog({super.key,required this.id,required this.data});final String id;final Map<String,dynamic> data;
  @override State<VerificationDialog> createState()=>_VerificationDialogState();
}
class _VerificationDialogState extends State<VerificationDialog>{
  bool busy=false;
  Future<void> decide(String status)async{
    setState(()=>busy=true);
    final user=FirebaseFirestore.instance.collection('users').doc(widget.id);
    final batch=FirebaseFirestore.instance.batch();
    batch.update(user,{'verificationStatus':status,'verified':status=='approved','verificationReviewedAt':FieldValue.serverTimestamp()});
    batch.set(FirebaseFirestore.instance.collection('admin_audit_logs').doc(),{'action':'verification_$status','targetUserId':widget.id,'createdAt':FieldValue.serverTimestamp()},SetOptions(merge:true));
    await batch.commit();
    if(mounted)Navigator.pop(context);
  }
  Widget image(String title,String? url)=>Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),const SizedBox(height:7),AspectRatio(aspectRatio:1.5,child:Container(decoration:BoxDecoration(color:AppColors.surfaceAlt,borderRadius:BorderRadius.circular(14),border:Border.all(color:AppColors.border)),clipBehavior:Clip.antiAlias,child:url==null||url.isEmpty?const Icon(Icons.image_not_supported_outlined,color:AppColors.textSecondary):Image.network(url,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image_outlined))))]));
  @override Widget build(BuildContext context){
    final x=widget.data;
    final front=(x['idFrontUrl']??x['verification']?['idFrontUrl'])?.toString(),back=(x['idBackUrl']??x['verification']?['idBackUrl'])?.toString(),selfie=(x['liveSelfieUrl']??x['verification']?['liveSelfieUrl'])?.toString();
    return AlertDialog(backgroundColor:AppColors.background,title:const Text('Verification review',style:TextStyle(fontWeight:FontWeight.w900)),content:SizedBox(width:850,child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text((x['displayName']??x['email']??widget.id).toString(),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)),const SizedBox(height:4),Text('${x['role']??'user'} · ${x['city']??'—'}, ${x['country']??'—'}',style:const TextStyle(color:AppColors.textSecondary)),const SizedBox(height:20),
      Row(children:[image('National ID — front',front),const SizedBox(width:10),image('National ID — back',back),const SizedBox(width:10),image('Live selfie',selfie)]),
      const SizedBox(height:16),const Text('Verify that the ID belongs to the same person shown in the live selfie. Do not approve unclear or mismatched submissions.',style:TextStyle(color:AppColors.textSecondary,height:1.4)),
    ]))),actions:[
      TextButton(onPressed:busy?null:()=>Navigator.pop(context),child:const Text('Close')),
      OutlinedButton(onPressed:busy?null:()=>decide('rejected'),style:OutlinedButton.styleFrom(foregroundColor:AppColors.error),child:const Text('Reject')),
      FilledButton(onPressed:busy?null:()=>decide('approved'),style:FilledButton.styleFrom(backgroundColor:AppColors.success),child:Text(busy?'Saving...':'Approve')),
    ]);
  }
}
