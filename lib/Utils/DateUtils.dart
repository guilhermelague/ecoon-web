class MyDateUtils {

  //=============================================================
  /// Recebe uma data padrão vinda do mysql e retorna um formato determinado pelo parametro option.
  /// 
  /// @Param `date` String de data
  /// 
  /// @Param `option` Opção desejada para formatar sendo:
  /// 
  /// [0] - JAN
  /// 
  /// [1] - 10 JAN
  /// 
  /// [2] - 20/01/2020
  /// 
  /// [3] - 20/01/2020 às 15h30min
  /// 
  /// [4] - 15h30min
  /// 
  /// [5] - JAN (2020)
  /// 
  /// [6] - 1 - mes
  //=============================================================
  static dateFormat(String date, int option){
    String formatedDate;
    String data;
    String dia;
    String mes;
    String ano;
    String hora;
    String min;
    // String seg;
    String horario;
    List<String> meses = ["x","JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"];

    if(date.length == 10){
      mes = date.split("-")[1];
      dia = date.split("-")[2];
      formatedDate = "$dia ${meses[int.parse(mes)]}";
    }else{
      date = DateTime.parse(date).toLocal().toString();
    
      data = date.split(" ")[0];
      horario = date.split(" ")[1].split(".")[0];
      
      ano = data.split("-")[0];
      mes = data.split("-")[1];
      dia = data.split("-")[2];

      hora = horario.split(":")[0];
      min = horario.split(":")[1];
      // seg = horario.split(":")[2];    

      if(option == 0){
        formatedDate = "${meses[int.parse(mes)]}";
      }else if(option == 1){
        formatedDate = "$dia ${meses[int.parse(mes)]}";
      }else if(option == 2){
        formatedDate = "$dia/$mes/$ano";
      }else if(option == 3){
        formatedDate = "$dia/$mes/$ano às ${hora}h${min}min";
      }else if(option == 4){
        formatedDate = "${hora}h${min}min";
      }else if(option == 5){
        formatedDate = "${meses[int.parse(mes)]} ($ano)";
      }else if(option == 6){
        formatedDate = "$mes";
      }
    }
    

    return formatedDate;
  }

  
}