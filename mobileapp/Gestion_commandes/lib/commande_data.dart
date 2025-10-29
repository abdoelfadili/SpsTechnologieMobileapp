import 'package:flutter/material.dart';

class CommandeData extends ChangeNotifier {
  int? _selectedClient;
  String? _dateCommande;
  String? _paymentMode;

  int? get selectedClient => _selectedClient;
  String? get dateCommande => _dateCommande;
  String? get paymentMode => _paymentMode;

  void updateCommandeData(int? selectedClient, String? dateCommande, String? paymentMode) {
    _selectedClient = selectedClient;
    _dateCommande = dateCommande;
    _paymentMode = paymentMode;
    notifyListeners();
  }
}

class CommandeDataProvider extends InheritedWidget {
  final CommandeData data;

  CommandeDataProvider({required this.data, required Widget child})
      : super(child: child);

  @override
  bool updateShouldNotify(CommandeDataProvider oldWidget) {
    return true;
  }

  static CommandeData of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CommandeDataProvider>()!.data;
  }
}