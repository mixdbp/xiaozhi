import 'package:flutter/material.dart';
import '../models/conversation_item.dart';
import '../services/xiaozhi_socket.dart';
import '../widgets/assistant_orb.dart';

class HomeScreen extends StatelessWidget {
  final SocketState socketState;
  final AssistantVisualState visualState;
  final bool listening;
  final List<ConversationItem> conversation;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  final VoidCallback onMicPressed;
  final String assistantName;

  const HomeScreen({super.key, required this.socketState, required this.visualState, required this.listening, required this.conversation, required this.onConnect, required this.onDisconnect, required this.onMicPressed, required this.assistantName});

  @override Widget build(BuildContext context) {
    final connected = socketState == SocketState.connected;
    final status = switch(socketState){
      SocketState.connected => 'Đã kết nối', SocketState.connecting => 'Đang kết nối…', SocketState.handshaking => 'Đang xác thực…', SocketState.error => 'Lỗi kết nối', _ => 'Chưa kết nối'};
    return SafeArea(child: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(22,20,22,0), child: Row(children:[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[Text(assistantName,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900)),const Text('Xiaozhi Assistant',style:TextStyle(color:Colors.white54))])),
        _StatusPill(text: status, ok: connected),
      ]))),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(22,42,22,18),child: Column(children:[
        AssistantOrb(state: visualState), const SizedBox(height:28),
        Text(_headline(), style: const TextStyle(fontSize:21,fontWeight:FontWeight.w800), textAlign: TextAlign.center), const SizedBox(height:7),
        Text(_caption(connected), style: const TextStyle(color:Colors.white54,height:1.45),textAlign:TextAlign.center),
        const SizedBox(height:22),
        if (!connected) FilledButton.icon(onPressed: socketState==SocketState.connecting||socketState==SocketState.handshaking?null:onConnect, icon:const Icon(Icons.link_rounded), label:const Text('Kết nối Xiaozhi'),style:FilledButton.styleFrom(minimumSize:const Size.fromHeight(54)))
        else Row(children:[
          Expanded(child: FilledButton.icon(onPressed:onMicPressed, icon:Icon(listening?Icons.stop_rounded:Icons.mic_rounded), label:Text(listening?'Dừng nghe':'Nói với Lily'),style:FilledButton.styleFrom(minimumSize:const Size.fromHeight(56)))),
          const SizedBox(width:10), IconButton.filledTonal(onPressed:onDisconnect,icon:const Icon(Icons.link_off_rounded),style:IconButton.styleFrom(minimumSize:const Size(56,56)))
        ])
      ]))),
      if (conversation.isNotEmpty) SliverPadding(padding: const EdgeInsets.fromLTRB(18,4,18,110),sliver:SliverList.builder(itemCount:conversation.length,itemBuilder:(c,i)=>_Bubble(item:conversation[i])))
      else const SliverToBoxAdapter(child:SizedBox(height:110)),
    ]));
  }

  String _headline()=>switch(visualState){AssistantVisualState.listening=>'Mình đang nghe…',AssistantVisualState.thinking=>'Đang suy nghĩ…',AssistantVisualState.speaking=>'Lily đang trả lời',AssistantVisualState.connecting=>'Đang kết nối…',AssistantVisualState.error=>'Có lỗi kết nối',_=>'Sẵn sàng khi bạn cần'};
  String _caption(bool connected)=>connected?(listening?'Bạn cứ nói tự nhiên, app đang gửi âm thanh tới Xiaozhi.':'Nhấn micro để bắt đầu cuộc trò chuyện.'):'App sẽ tự lấy cấu hình từ Xiaozhi và hiện mã liên kết nếu thiết bị chưa được bind.';
}

class _StatusPill extends StatelessWidget{final String text;final bool ok;const _StatusPill({required this.text,required this.ok});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:(ok?Colors.greenAccent:Colors.white).withOpacity(.07),borderRadius:BorderRadius.circular(99)),child:Row(children:[Icon(Icons.circle,size:8,color:ok?Colors.greenAccent:Colors.white38),const SizedBox(width:7),Text(text,style:const TextStyle(fontSize:12))]));}
class _Bubble extends StatelessWidget{final ConversationItem item;const _Bubble({required this.item});@override Widget build(BuildContext context){final user=item.role==ConversationRole.user;return Align(alignment:user?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.symmetric(horizontal:15,vertical:12),constraints:const BoxConstraints(maxWidth:330),decoration:BoxDecoration(color:user?const Color(0xFF765FFF):const Color(0xFF151A29),borderRadius:BorderRadius.circular(18)),child:Text(item.text,style:const TextStyle(height:1.4))));}}
