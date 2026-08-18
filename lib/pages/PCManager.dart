import 'dart:io';

import 'package:jarvis/pages/MicManager.dart';

class commandInterpretor{
  //execute a different actions based on command key words
  static late String commandType;
  static late String keyRequest;

  static void runCommand(List<String> inputCommand, List<String> rawCommand){
    commandType = inputCommand[0];
    //Based on the command type assign the keyRequest and deploy an action with that keyRequest
    switch(commandType){
      case 'open':
        keyRequest = inputCommand[1];
        execute(appManager().appMap[keyRequest]!, browserManager().appPlaceHolder, false);
        break;
      case 'play':
        keyRequest = rawCommand.remove(commandType).toString();
        execute(keyRequest, expressRequest(browserManager.youtubePathConstant + keyRequest), true);
        break;
      case 'whats':
        keyRequest = rawCommand.remove(commandType).toString();
        execute(keyRequest, browserManager().googlePathConstant1 + keyRequest + browserManager().googlePathConstant2, true);
        break;
      case 'start':
        keyRequest = rawCommand.remove(commandType).toString();
        execute(keyRequest, browserManager().googlePathConstant1 + keyRequest + browserManager().googlePathConstant2, true);
        break;
      default:
        break;
    }
  }

  //Convert key request to have + spaces
  static String expressRequest(String request){
    String polishedRequest = request.replaceAll(' ', '+');
    return polishedRequest;
  }

  static Future<void> execute(String targetApp, String targetPath, bool isBrowser) async {
    String exePath = "";
    if(isBrowser){
      exePath = targetPath;
    }
    else{
      //put the target app through the directory map
      exePath = targetApp;
    }
    try {
    await Process.run('cmd', ['/c', 'start', exePath]);
    } catch (e) {
      print('Failed to open application: $e');
    }
  }
}

class appManager{
  List<String> appList = KeywordConstants().apps;
  //add constant for opening a spotify search with the key request
  late Map<String, String> appMap = {
    appList[6]: 'code',
    appList[7]: 'code',
    appList[5]: 'taskmgr',
    appList[1]: '"" "C:\Riot Games\Riot Client\RiotClientServices.exe" --launch-product=valorant --patchline=live',
    appList[2]: '"" "C:\Riot Games\Riot Client\RiotClientServices.exe" --launch-product=valorant --patchline=live',
    appList[4]: '"" "%LocalAppData%\Discord\Update.exe" --processStart Discord.exe',   
    appList[0]: '"" "C:\Program Files (x86)\Steam\steam.exe"',
    appList[8]: '"" "C:\Program Files\JetBrains\IntelliJ IDEA 2026.1.1\bin\idea64.exe"',
    appList[9]: '"" "C:\Program Files\JetBrains\PyCharm 2026.2.1\bin\pycharm64.exe"',
    appList[3]: '"" "C:\XboxGames\Minecraft Launcher\Content\Minecraft.exe"'
  };
}

class browserManager{
  //add constant for opening a search page with an inquirey for whats
  //add constant for opening a youtube search with the key request
  static String youtubePathConstant = 'https://www.youtube.com/results?search_query=';
  String googlePathConstant1 = 'https://www.google.com/search?client=opera-gx&q=';
  String googlePathConstant2 = '&sourceid=opera&ie=UTF-8&oe=UTF-8';
  String appPlaceHolder = 'ktdwdybm';
}