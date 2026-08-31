import 'dart:async';
import 'package:flutter/material.dart';
import '../models/conversation_item.dart';
import '../models/xiaozhi_settings.dart';
import '../services/audio_service.dart';
import '../services/provisioning_service.dart';
import '../services/settings_service.dart';
import '../services/xiaozhi_socket.dart';
import '../widgets/assistant_orb.dart';
import 'activation_dialog.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget{const HomeShell({super.key});@override State<HomeShell> createState()=>_HomeShellState();}
class _HomeShellState extends State<HomeShell>{
  final settingsService=SettingsService();final provision=ProvisioningService();final socket=XiaozhiSocket();final audio=XiaozhiAudioService();
  XiaozhiSettings settings=const XiaozhiSettings();SocketState socketState=SocketState.disconnected;AssistantVisualState visual=AssistantVisualState.idle;bool listening=false;bool busyProvision=false;int index=0;
  final conversation=<ConversationItem>[];StreamSubscription? ss,es,as;Timer? activationTimer;bool activationDialogOpen=false;
  @override void initState(){super.initState();_init();ss=socket.state.listen((s){if(!mounted)return;setState((){socketState=s;if(s==SocketState.connecting||s==SocketState.handshaking)visual=AssistantVisualState.connecting;if(s==SocketState.error)visual=AssistantVisualState.error;if(s==SocketState.connected&&visual==AssistantVisualState.connecting)visual=AssistantVisualState.idle;});});es=socket.events.listen(_onEvent);as=socket.audio.listen((data)async{await audio.configureOutput(socket.outputSampleRate);await audio.playOpus(data);});}
  Future<void> _init()async{final s=await settingsService.load();await audio.initialize();if(mounted)setState(()=>settings=s);}

  Future<void> _connect()async{if(busyProvision)return;setState(()=>busyProvision=true);try{
    var result=await provision.check(settings);await _applySettings(result.settings);
    if(result.needsActivation){setState(()=>busyProvision=false);await _showActivation(result.activation!);return;}
    if(settings.wsUrl.isEmpty)throw Exception('OTA chưa trả về WebSocket URL');
    await socket.connect(settings);
  }catch(e){if(mounted){setState(()=>visual=AssistantVisualState.error);_snack('Không thể kết nối: $e');}}finally{if(mounted)setState(()=>busyProvision=false);}}

  Future<void> _showActivation(ActivationInfo info)async{
    if(activationDialogOpen)return;activationDialogOpen=true;
    activationTimer=Timer.periodic(const Duration(seconds:3),(t)async{
      final r=await provision.pollActivation(settings);if(r==ActivationPollResult.activated){t.cancel();try{final refreshed=await provision.check(settings);await _applySettings(refreshed.settings.copyWith(provisioned:true));if(mounted&&Navigator.of(context,rootNavigator:true).canPop())Navigator.of(context,rootNavigator:true).pop();activationDialogOpen=false;_snack('Liên kết Xiaozhi thành công');await _connect();}catch(e){_snack('Đã bind nhưng chưa lấy được cấu hình: $e');}}
    });
    if(!mounted)return;await showDialog(context:context,barrierDismissible:false,builder:(_)=>ActivationDialog(info:info,onCancel:(){activationTimer?.cancel();activationDialogOpen=false;Navigator.pop(context);}));activationDialogOpen=false;
  }

  Future<void> _applySettings(XiaozhiSettings s)async{await settingsService.save(s);if(mounted)setState(()=>settings=s);}
  Future<void> _disconnect()async{await _stopListening();await socket.disconnect();if(mounted)setState(()=>visual=AssistantVisualState.idle);}
  Future<void> _toggleMic()async{if(socketState!=SocketState.connected)return;if(listening){await _stopListening();}else{if(visual==AssistantVisualState.speaking){socket.abort(reason:'wake_word_detected');await audio.stopPlayback();}socket.startListening(mode:'auto');await audio.startCapture(socket.sendOpus);if(mounted)setState((){listening=true;visual=AssistantVisualState.listening;});}}
  Future<void> _stopListening()async{if(!listening)return;await audio.stopCapture();socket.stopListening();if(mounted)setState((){listening=false;visual=AssistantVisualState.thinking;});}

  void _onEvent(XiaozhiEvent e){if(!mounted)return;final d=e.data;if(e.type=='stt'){final text='${d['text']??''}'.trim();if(text.isNotEmpty)setState((){conversation.add(ConversationItem(role:ConversationRole.user,text:text,time:DateTime.now()));visual=AssistantVisualState.thinking;});}
    if(e.type=='tts'){final state='${d['state']??''}';if(state=='start')setState(()=>visual=AssistantVisualState.speaking);if(state=='sentence_start'){final text='${d['text']??''}'.trim();if(text.isNotEmpty)setState(()=>conversation.add(ConversationItem(role:ConversationRole.assistant,text:text,time:DateTime.now())));}if(state=='stop')setState(()=>visual=AssistantVisualState.idle);}
    if(e.type=='llm'){final text='${d['text']??''}'.trim();if(text.isNotEmpty&&text.length>1)setState(()=>conversation.add(ConversationItem(role:ConversationRole.system,text:text,time:DateTime.now())));}
    if(e.type=='error')_snack('${d['message']??'Lỗi WebSocket'}');
  }
  Future<void> _resetIdentity()async{await _disconnect();final s=await settingsService.resetIdentity(settings);setState(()=>settings=s);_snack('Đã tạo Device ID mới. Lần kết nối tới sẽ bind lại.');}
  void _snack(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
  @override void dispose(){activationTimer?.cancel();ss?.cancel();es?.cancel();as?.cancel();socket.dispose();provision.dispose();audio.dispose();super.dispose();}
  @override Widget build(BuildContext context){final screens=[HomeScreen(socketState:socketState,visualState:visual,listening:listening,conversation:conversation,onConnect:_connect,onDisconnect:_disconnect,onMicPressed:_toggleMic,assistantName:settings.assistantName),SettingsScreen(settings:settings,onSave:_applySettings,onResetIdentity:_resetIdentity)];return Scaffold(extendBody:true,body:IndexedStack(index:index,children:screens),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),backgroundColor:const Color(0xF0111522),indicatorColor:const Color(0xFF6F55E8),destinations:const[NavigationDestination(icon:Icon(Icons.auto_awesome_rounded),label:'Lily'),NavigationDestination(icon:Icon(Icons.tune_rounded),label:'Cài đặt')]));}
}
