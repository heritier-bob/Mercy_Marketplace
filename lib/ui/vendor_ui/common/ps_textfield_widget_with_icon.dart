import 'package:flutter/material.dart';
import '../../../../../../config/ps_colors.dart';
import '../../../core/vendor/utils/utils.dart';

class PsTextFieldWidgetWithIcon extends StatelessWidget {
  const PsTextFieldWidgetWithIcon(
      {this.textEditingController,
      this.hintText,
      this.height = 48.0,
      this.keyboardType = TextInputType.text,
      this.onTextChanged,
      this.clickEnterFunction,
      this.clickSearchButton});

  final TextEditingController? textEditingController;
  final String? hintText;
  final double height;
  final TextInputType keyboardType;
  final Function? clickEnterFunction;
  final Function? clickSearchButton;
  final Function(String)? onTextChanged;

  @override
  Widget build(BuildContext context) {
    final Widget _productTextFieldWidget = TextField(
      keyboardType: keyboardType,
      maxLines: 1,
      textAlignVertical: TextAlignVertical.center,
      textAlign: TextAlign.left,
      textInputAction: TextInputAction.search,
      controller: textEditingController,
      onChanged: onTextChanged,
      style: const TextStyle(color: Colors.black, fontSize: 14), // Texte NOIR forcé
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.only(left: 12.0, bottom: 12.0),
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: InkWell(
            child: Icon(Icons.search, color: PsColors.primary500),
            onTap: () {
              if (clickSearchButton != null) clickSearchButton!();
            }),
      ),
      onSubmitted: (String value) {
        if (clickEnterFunction != null) clickEnterFunction!();
      },
    );

    return Container(
      width: double.infinity,
      height: height,
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white, // Fond BLANC forcé pour être visible
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.black, width: 1.5), // Bordure NOIRE bien visible
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: _productTextFieldWidget,
    );
  }
}

class PsTextFieldWidgetWithIcon2 extends StatelessWidget {
  const PsTextFieldWidgetWithIcon2(
      {this.textEditingController,
      this.hintText,
      this.height = 44.0,
      this.keyboardType = TextInputType.text,
      this.clickEnterFunction,
      this.onTap,
      this.clickSearchButton});

  final TextEditingController? textEditingController;
  final String? hintText;
  final double height;
  final TextInputType keyboardType;
  final Function? clickEnterFunction;
  final Function? clickSearchButton;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4.0),
          border: Border.all(color: Colors.black26),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
              textEditingController!.text == '' ? hintText! : textEditingController!.text,
              style: const TextStyle(color: Colors.black, fontSize: 14)),
        ),
      ),
    );
  }
}
