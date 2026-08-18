// ignore_for_file: non_constant_identifier_names
import 'dart:core';
import 'package:jarvis/pages/PCManager.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show arrowUp, rootBundle, PhysicalKeyboardKey;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

class KeywordConstants {  
  static String wakeWord = 'darwin';
  static String s_App = 'open';
  static String s_Entertainment = 'play';
  static String s_Inquiry = 'whats'; //doesn't inlcude apostrophe
  static String s_Timer = 'start';
  static String h_Lights = 'turn';
  static List<String> commandOptions = [s_App, s_Entertainment, s_Inquiry, s_Timer, h_Lights];
  static List<String> appOptions = ['steam', 'valorant', 'val', 'minecraft', 'discord', 'task manager', 'vs code', 'visual studio', 'intelli j', 'pycharm'];
  List<String> apps = ['steam', 'valorant', 'val', 'minecraft', 'discord', 'task manager', 'vs code', 'visual studio', 'intelli j', 'pycharm'];
  static List<String> browserOptions = ['docs'];
  List<String> rooms = ['living room', 'kitchen', 'hallway', 'bathroom'];
  static List<String> roomOptions = ['living room', 'kitchen', 'hallway', 'bathroom'];  
  static List<List<String>> masterKeywords = [commandOptions, appOptions, roomOptions];
  
  //Fixed mapping add dynamic later
  late Map<String, int> baseRoomsWrite = {
    rooms[0]: 5,
    rooms[1]: 6,
    rooms[2]: 9,
    rooms[3]: 10,
  };

  late Map<String, String> baseRoomsRead = {
    rooms[0]: 'A0',
    rooms[1]: 'A1',
    rooms[2]: 'A2',
    rooms[3]: 'A3',
  };
}

class micManager extends State{
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  List<String> latestWords = [];
  late HotKey wakeKey;
  late bool isWakeKeyActive;
  late String chosenCommand;
  int wigContainerTrans = 0;
  int wigCircleTrans = 0;

  @override
  void initState() {
    initListener();
    setState(() {});
  }

  void initListener() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    WidgetsFlutterBinding.ensureInitialized();
    isWakeKeyActive = false;
    wakeKey = HotKey(
      key: PhysicalKeyboardKey.arrowUp,
      scope: HotKeyScope.system,
      modifiers: [HotKeyModifier.alt],
    );

    _speechEnabled = await _speechToText.initialize();
    for(int i = 0; i < KeywordConstants().rooms.length; i++){
        //could cause all rooms to default to false upon app init
        prefs.getBool(KeywordConstants().rooms[i]) ?? false;
    }
    setState(() {});
  }

  //Main mic input logic
  void micHandler(){
    _stopListening();
    _adjustTrans();
    if(isWakeKeyActive){
      _startListening();
      _adjustTrans();
    }
    if(isWakeActive() && !isWakeKeyActive){
      List<String> rawCommand = latestWords;
      List<String> interpretedCommand = stripCommand();
      commandInterpretor.runCommand(interpretedCommand, rawCommand);
    } 
  }

  //Activates mic listener based on wake word, wake key and present command
  bool isWakeActive(){
    bool activeWakeWord = false;

    int wakeIndex = 0;
    if(latestWords.contains(KeywordConstants.wakeWord) && isCommandWordActive()){
      activeWakeWord = true;
      //cut useless text before keyword
      if(wakeIndex != 0){
        latestWords.removeRange(0, wakeIndex-1);
      }
    }
    
    if(!activeWakeWord){
      latestWords.clear();
    }

    return activeWakeWord;
  }

  //Verifies command
  bool isCommandWordActive(){
    bool commandPresent = false;
    for(var command in KeywordConstants.commandOptions){
      if(latestWords.contains(command)){
        commandPresent = true;
        chosenCommand = command;
        break;
      }
    }
    return commandPresent;
  }

  List<String> stripCommand(){
    List<String> promptKeyWords = []; //feeds into command interpretor
    for(var listedCommands in KeywordConstants.masterKeywords){
      //latestWords
      for(var keyword in listedCommands){
        if(latestWords.contains(keyword)){
          promptKeyWords.add(keyword);
        }
      }
    }
    return promptKeyWords;
  }

  //Verifies key
  void isKeyActive() async {
    await hotKeyManager.register(
      wakeKey, 

      //current system requires key to be held down to speak
      keyUpHandler: (wakeKey) {
        isWakeKeyActive = false;
      },

      keyDownHandler: (wakeKey) {
        isWakeKeyActive = true;
      }
    );
  
  }

  //mic utilities
  void _startListening() async {
    await _speechToText.listen(onResult: _onSpeechResult);
    setState(() {});
    _speechEnabled = true;
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {});
    _speechEnabled = false;
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      latestWords = result.recognizedWords.split(RegExp(r'\s+'));
    });
  }

  void _adjustTrans(){
    if(_speechEnabled){
      wigCircleTrans = 255;
      wigContainerTrans = 135;
    }
    wigCircleTrans = 0;
    wigContainerTrans = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.transparent, // Crucial for transparency
        body: Center(
        child: Container(
          width: 300,
          height: 100,
          decoration: BoxDecoration(
            color: Color.fromARGB(135, 1, 1, 1), // Your widget background color
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
            return Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 255, 255, 255),
                shape: BoxShape.circle,
              ),
            );
        }),

          ),
        ),
      ),
    );
  }
}