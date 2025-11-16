import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  String weightUnit = 'kg';
  final TextEditingController weightController = TextEditingController();
  String heightUnit = 'cm';
  final TextEditingController heightController = TextEditingController();
  final TextEditingController heightFeetController = TextEditingController();
  final TextEditingController heightInchController = TextEditingController();
  double? bmi;
  String? bmiCategory;
  Color? bmiColor;
  double poundsToKg(double lb) => lb * 0.45359237;
  double cmToMeters(double cm) => cm / 100;
  double feetInchToMeters(double ft, double inch) => ((ft * 12) + inch) * 0.0254;

  void calculateBMI() {
    try {
      double? weight = double.tryParse(weightController.text);
      if (weight == null) {
        showError('Enter a valid weight');
        return;
      }
      double? heightM;
      if (weightUnit == 'lb') weight = poundsToKg(weight);
      if (heightUnit == 'm') {
        heightM = double.tryParse(heightController.text);
      } else if (heightUnit == 'cm') {
        double? cm = double.tryParse(heightController.text);
        if (cm != null) heightM = cmToMeters(cm);
      } else {
        double? ft = double.tryParse(heightFeetController.text);
        double? inch = double.tryParse(heightInchController.text);
        if (ft == null || inch == null) {
          showError('Enter valid feet and inches');
          return;
        }
        if (inch >= 12) {
          ft += (inch ~/ 12);
          inch = inch % 12;
        }
        heightM = feetInchToMeters(ft, inch);
      }
      if (heightM == null || heightM <= 0) {
        showError('Enter a valid height');
        return;
      }
      double result = weight / (heightM * heightM);
      setState(() {
        bmi = result;
        updateCategory(result);
      });
    } catch (_) {
      showError('Invalid input');
    }
  }

  void updateCategory(double value) {
    if (value < 18.5) {
      bmiCategory = 'Underweight';
      bmiColor = Colors.blue;
    } else if (value < 25) {
      bmiCategory = 'Normal';
      bmiColor = Colors.green;
    } else if (value < 30) {
      bmiCategory = 'Overweight';
      bmiColor = Colors.orange;
    } else {
      bmiCategory = 'Obese';
      bmiColor = Colors.red;
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Weight'),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: weightController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: const InputDecoration(labelText: 'Enter weight'),
                ),
              ),
              const SizedBox(width: 10),
              ToggleButtons(
                isSelected: [weightUnit == 'kg', weightUnit == 'lb'],
                onPressed: (i) => setState(() => weightUnit = i == 0 ? 'kg' : 'lb'),
                children: const [Padding(padding: EdgeInsets.all(8), child: Text('KG')), Padding(padding: EdgeInsets.all(8), child: Text('LB'))],
              )
            ]),
            const SizedBox(height: 20),
            const Text('Height'),
            Row(children: [
              ToggleButtons(
                isSelected: [heightUnit == 'm', heightUnit == 'cm', heightUnit == 'ft'],
                onPressed: (i) => setState(() => heightUnit = ['m', 'cm', 'ft'][i]),
                children: const [
                  Padding(padding: EdgeInsets.all(8), child: Text('M')),
                  Padding(padding: EdgeInsets.all(8), child: Text('CM')),
                  Padding(padding: EdgeInsets.all(8), child: Text('FT/IN')),
                ],
              )
            ]),
            const SizedBox(height: 10),
            if (heightUnit == 'm' || heightUnit == 'cm')
              TextField(
                controller: heightController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: InputDecoration(
                  labelText: 'Enter height (${heightUnit.toUpperCase()})',
                ),
              ),
            if (heightUnit == 'ft')
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: heightFeetController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    decoration: const InputDecoration(labelText: 'Feet'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: heightInchController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    decoration: const InputDecoration(labelText: 'Inches'),
                  ),
                ),
              ]),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: calculateBMI,
                child: const Text('Calculate BMI'),
              ),
            ),
            const SizedBox(height: 20),
            if (bmi != null)
              Card(
                color: bmiColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('BMI: ${bmi!.toStringAsFixed(1)}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 6),
                      Chip(
                        backgroundColor: Colors.white,
                        label: Text(bmiCategory!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
