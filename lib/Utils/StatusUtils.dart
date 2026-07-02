import 'package:flutter/material.dart';

class StatusUtils {
  
  //=============================================================
  /// 
  //=============================================================
  static MaterialAccentColor corStatus(String status){
    MaterialAccentColor color;
    if(status == "Em aberto"){
      color = Colors.yellowAccent;
    }else if(status == "Atendida"){
      color = Colors.greenAccent;
    }else if(status == "Falsa"){
      color = Colors.redAccent;
    }

    return color;
  } 
}