// lib/screens/survey_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SurveyScreen extends StatefulWidget {
  const SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _surveyType = 'demand';

  void _submitSurvey() {
    if (_formKey.currentState!.validate()) {
      // In a real app, you would send this data to a server
      final title = _titleController.text;
      final description = _descriptionController.text;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('survey_submitted'.tr())),
      );

      print('Survey Submitted: Type: $_surveyType, Title: $title, Description: $description');
      
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('survey'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('raise_issue_title'.tr(), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              // Survey Type Radio Buttons
              SegmentedButton<String>(
                segments: <ButtonSegment<String>>[
                  ButtonSegment<String>(value: 'demand', label: Text('raise_demand'.tr()), icon: const Icon(Icons.lightbulb)),
                  ButtonSegment<String>(value: 'complaint', label: Text('raise_complaint'.tr()), icon: const Icon(Icons.error)),
                ],
                selected: {_surveyType},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() => _surveyType = newSelection.first);
                },
              ),
              const SizedBox(height: 24),
              
              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'issue_title'.tr(),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (value) => value == null || value.isEmpty ? 'field_required'.tr() : null,
              ),
              const SizedBox(height: 16),
              
              // Description Field
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'issue_description'.tr(),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 5,
                validator: (value) => value == null || value.isEmpty ? 'field_required'.tr() : null,
              ),
              const SizedBox(height: 32),
              
              // Submit Button
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: Text('submit'.tr()),
                onPressed: _submitSurvey,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}