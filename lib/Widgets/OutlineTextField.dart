import 'package:flutter/material.dart';

class OutlineTextField extends StatelessWidget {
  final bool obscureText;
  final bool readOnly;
  final TextEditingController controller;
  final String labelText;
  final int maxLength;
  final TextInputType keyboardType;
  final GestureTapCallback onTap;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onEditingComplete;
  final FocusNode focusNode;

  const OutlineTextField({Key key, this.obscureText = false, this.controller, this.labelText, this.onChanged, this.onSubmitted, this.maxLength, this.keyboardType, this.focusNode, this.onEditingComplete, this.readOnly = false, this.onTap}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return TextField(
        controller: controller,
        cursorColor: Colors.white,
        style: TextStyle(color: Colors.white),
        obscureText: obscureText,
        maxLength: maxLength,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.all(Radius.circular(9.0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 1.5)
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white)
          ),
          contentPadding: EdgeInsets.all(15),
          isDense: true,
          hintStyle: TextStyle(fontSize: 15),
          labelText: labelText,
          counterText: "",
          labelStyle: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w500)
        ),
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        onEditingComplete: onEditingComplete,
        focusNode: focusNode,
                
      );
  }
}