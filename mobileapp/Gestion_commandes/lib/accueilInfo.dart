// import 'package:flutter/material.dart';
// import 'package:frontend/panier_tab.dart';
// import 'package:frontend/passerCommande.dart';

// class AccueilInfo extends StatefulWidget {
//  AccueilInfo({
//   this.selectedClient,
//    this.dateCommande,
//    this.paymentMode,
// });
// // 
// final int? selectedClient;
// final String? dateCommande;
// final String? paymentMode;


//   @override
//   _AccueilInfoState createState() => _AccueilInfoState();
// }

// class _AccueilInfoState extends State<AccueilInfo> {
//   int _currentIndex = 0;
//   late List<Widget> _children = [
//     PasserCommande(),
//         PanierScreen(
//       selectedClient: widget.selectedClient,
//       dateCommande: widget.dateCommande,
//       paymentMode: widget.paymentMode,
//     ),

//   ];

//   // Méthode pour changer l'index de la BottomNavigationBar
//   void onTabTapped(int index) {
//     setState(() {
//       _currentIndex = index;
//     });
//   }

  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _children[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: onTabTapped,
//         items: [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.list),
//             label: 'Commande',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.shopping_cart),
//             label: 'Panier',
//           ),
//         ],
//       ),
//     );
//   }
// }
