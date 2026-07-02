import 'package:ecoon_web/Services/Config.dart';
import 'package:flutter/material.dart';

class RetangleButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const RetangleButton({Key key, this.onPressed, this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ButtonTheme(
      height: 50.0,
      minWidth: 500,
      child: RaisedButton(
        onPressed: onPressed,
        color: Colors.white,
        child: Text(
          text,
          style: TextStyle(color: verdeWhats),
        ),
        shape: new RoundedRectangleBorder(borderRadius: new BorderRadius.circular(5)),
      ),
    );
  }
}