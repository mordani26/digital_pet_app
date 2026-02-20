import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 50;

  final TextEditingController _nameController = TextEditingController();
  Timer? _hungerTimer;
  Timer? _winTimer;

  bool isGameOver = false;
  bool isWinner = false;

  void _playWithPet() {
    if (isGameOver || isWinner) return;

    setState(() {
      happinessLevel += 10;
      if (happinessLevel > 100) happinessLevel = 100;

      energyLevel -= 10;
      if (energyLevel < 0) energyLevel = 0;

      _updateHunger();
    });

    _checkWinLoss();
  }

  void _feedPet() {
    if (isGameOver || isWinner) return;

    setState(() {
      hungerLevel -= 10;
      if (hungerLevel < 0) hungerLevel = 0;

      energyLevel += 5;
      if (energyLevel > 100) energyLevel = 100;

      _updateHappiness();
    });

    _checkWinLoss();
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }

    if (happinessLevel < 0) happinessLevel = 0;
    if (happinessLevel > 100) happinessLevel = 100;
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;

      if (hungerLevel > 100) hungerLevel = 100;

      if (hungerLevel >= 80) happinessLevel -= 10;
      if (hungerLevel >= 100) happinessLevel -= 10;

      if (happinessLevel < 0) happinessLevel = 0;
      if (happinessLevel > 100) happinessLevel = 100;
    });
  }

  void _autoIncreaseHunger(Timer timer) {
    if (isGameOver || isWinner) return;

    setState(() {
      hungerLevel += 5;

      if (hungerLevel > 100) hungerLevel = 100;

      if (hungerLevel >= 80) happinessLevel -= 10;
      if (hungerLevel >= 100) happinessLevel -= 10;

      if (happinessLevel < 0) happinessLevel = 0;
      if (happinessLevel > 100) happinessLevel = 100;
    });

    _checkWinLoss();
  }

  void _checkWinLoss() {
    if (isGameOver || isWinner) return;

    if (hungerLevel >= 100 && happinessLevel <= 10) {
      setState(() {
        isGameOver = true;
      });
      _hungerTimer?.cancel();
      _winTimer?.cancel();
      return;
    }

    if (happinessLevel > 80) {
      _winTimer ??= Timer(const Duration(minutes: 3), () {
        if (!mounted) return;
        if (happinessLevel > 80 && !isGameOver) {
          setState(() {
            isWinner = true;
          });
          _hungerTimer?.cancel();
        }
      });
    } else {
      _winTimer?.cancel();
      _winTimer = null;
    }
  }

  String _getMood() {
    if (hungerLevel >= 80) {
      return "Hungry 🍽️";
    } else if (happinessLevel >= 70) {
      return "Happy 😊";
    } else if (happinessLevel >= 40) {
      return "Okay 😐";
    } else {
      return "Sad 😢";
    }
  }

  Color _moodColor(double happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  void _setPetName() {
    setState(() {
      petName = _nameController.text.trim().isEmpty
          ? "Your Pet"
          : _nameController.text.trim();
    });
  }

  @override
  void initState() {
    super.initState();
    _hungerTimer =
        Timer.periodic(const Duration(seconds: 10), _autoIncreaseHunger);
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter pet name',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              ElevatedButton(
                onPressed: _setPetName,
                child: Text('Set Name'),
              ),
              SizedBox(height: 20.0),
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel.toDouble()),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/pet_image.png',
                  width: 180,
                  height: 180,
                ),
              ),
              SizedBox(height: 16.0),
              Text('Name: $petName',
                  style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 16.0),
              Text('Happiness Level: $happinessLevel',
                  style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 16.0),
              Text('Hunger Level: $hungerLevel',
                  style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 16.0),
              Text('Energy Level: $energyLevel',
                  style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 10.0),
              SizedBox(
                width: 260,
                child: LinearProgressIndicator(
                  value: energyLevel / 100,
                  minHeight: 10,
                ),
              ),
              SizedBox(height: 16.0),
              Text('Mood: ${_getMood()}',
                  style: TextStyle(fontSize: 22.0)),
              SizedBox(height: 20.0),
              if (isWinner)
                Text('You Win!',
                    style: TextStyle(fontSize: 28.0))
              else if (isGameOver)
                Text('Game Over',
                    style: TextStyle(fontSize: 28.0)),
              SizedBox(height: 12.0),
              ElevatedButton(
                onPressed: _playWithPet,
                child: Text('Play with Your Pet'),
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _feedPet,
                child: Text('Feed Your Pet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
