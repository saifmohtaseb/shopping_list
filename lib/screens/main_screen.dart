import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/screens/new_item.dart';
import 'package:http/http.dart' as http;

class MainScreen extends StatefulWidget {
  MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String? _error;
  List<GroceryItem> _groceryItems = [];
  var isloading = true;
  @override
  void initState() {
    _loadItems();
    super.initState();
  }
  

  void _loadItems() async {
    final url = Uri.https(
      'flutter-test01-9cd00-default-rtdb.firebaseio.com',
      'shopping-List.json',
    );
  try{
     final response = await http.get(url);
    if (response.statusCode > 400) {
      setState(() {
        _error = 'Failed To Fetch Data, Try Again Later';
      });
      return;
    }
    if(response.body=='null'){
      setState(() {
        isloading=false;
      });
      return;
    }
    final Map<String, dynamic> listData = json.decode(response.body);
    final List<GroceryItem> loadedItems = [];
    for (final item in listData.entries) {
      final category = categories.entries.firstWhere((catItem) {
        return catItem.value.name == item.value['category'];
      }).value;
      loadedItems.add(
        GroceryItem(
          category: category,
          id: item.key,
          name: item.value['name'],
          quantity: item.value['quantity'],
        ),
      );
    }
    setState(() {
      _groceryItems = loadedItems;
      isloading = false;
    });

  }
  catch(error){
    setState(() {
        _error = 'Something Went Wrong,Check Your Connection';
      });
      return;
  }
     }

  void _addItem() async {
    final newItem = await Navigator.of(
      context,
    ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => NewItem()));

    if (newItem == null) {
      return;
    }
    setState(() {
      _groceryItems.add(newItem);
    });
  }

  void _removeItem(GroceryItem item) async {
    final index = _groceryItems.indexOf(item);
    setState(() {
      _groceryItems.remove(item);
    });
    final url = Uri.https(
      'flutter-test01-9cd00-default-rtdb.firebaseio.com',
      'shopping-List/${item.id}.json',
    );
    final response = await http.delete(url);
    if (response.statusCode >= 400) {
      setState(() {
        _groceryItems.insert(index, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget activeScreen = Center(
      child: Text('There Are No Groceries Try to add Some'),
    );

    if (isloading) {
      activeScreen = Center(child: CircularProgressIndicator());
    }
    if (_groceryItems.isNotEmpty) {
      activeScreen = ListView.builder(
        itemCount: _groceryItems.length,
        itemBuilder: (context, index) => Dismissible(
          onDismissed: (direction) => _removeItem(_groceryItems[index]),
          key: ValueKey(_groceryItems[index].id),
          child: ListTile(
            title: Text(_groceryItems[index].name),
            leading: Container(
              color: _groceryItems[index].category.color,
              height: 24,
              width: 24,
            ),
            trailing: Text(_groceryItems[index].quantity.toString()),
          ),
        ),
      );
    }
    if (_error != null) {
      activeScreen = Center(child: Text(_error!));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Groceries'),
        actions: [IconButton(onPressed: _addItem, icon: const Icon(Icons.add))],
      ),
      body: activeScreen,
    );
  }
}
