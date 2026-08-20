import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/admin_ui.dart';

class BookingsScreen extends StatelessWidget{const BookingsScreen({super.key});
 @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Column(children:[
  const PageHeader(title:'Bookings & payments',subtitle:'Operational view of marketplace bookings, confirmation and disputes.'),
  const SizedBox(height:20),
  Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('bookings').limit(250).snapshots(),builder:(c,s){
   if(!s.hasData)return const LoadingView();if(s.data!.docs.isEmpty)return const EmptyState(icon:Icons.confirmation_number_outlined,title:'No bookings yet',subtitle:'Marketplace bookings will appear here in real time.');
   return ListView.separated(itemCount:s.data!.docs.length,separatorBuilder:(_,__)=>const SizedBox(height:9),itemBuilder:(_,i){final d=s.data!.docs[i],x=d.data();return Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppColors.border)),child:Row(children:[
    const Icon(Icons.receipt_long_outlined,color:AppColors.primary),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((x['experienceTitle']??'Booking ${d.id.substring(0,d.id.length>8?8:d.id.length)}').toString(),style:const TextStyle(fontWeight:FontWeight.w900)),Text('${x['guestName']??x['userId']??'Guest'} · ${x['guests']??1} guest(s) · \$${x['total']??x['amount']??0}',style:const TextStyle(color:AppColors.textSecondary,fontSize:12))])),StatusPill((x['status']??'pending').toString())
   ]));});
  }))
 ]));
}
