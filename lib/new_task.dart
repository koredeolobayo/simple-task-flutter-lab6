import 'package:flutter/material.dart';
import 'task.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class NewTaskPage extends StatefulWidget {
final Task? existingTask;

const NewTaskPage({super.key, this.existingTask});

  @override
  State<NewTaskPage> createState() => _NewTaskPageState();
}

class _NewTaskPageState extends State<NewTaskPage> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  Color selectedColor = const Color(0xFFF8BBD0);
  String? selectedImage;
  final ImagePicker picker = ImagePicker();

  final List<Color> taskColors = [
    const Color(0xFFF8BBD0),
    const Color(0xFFE1BEE7),
    const Color(0xFFC8E6C9),
  ];

  final List<String> colorNames = [
    'Pink',
    'Lavender',
    'Mint',
  ];
@override
void initState() {
  super.initState();

  final task = widget.existingTask;

  if (task != null) {
    titleController.text = task.title;
    descriptionController.text = task.description;
    selectedDate = task.deadline;
    selectedColor = task.color;
    selectedImage = task.img;
  }
}

Future<void> pickImage(ImageSource source) async {
  final XFile? image = await picker.pickImage(
    source: source,
    imageQuality: 80,
  );

  if (image == null) return;

  final directory = await getApplicationDocumentsDirectory();

  final fileName =
      '${DateTime.now().microsecondsSinceEpoch}${p.extension(image.path)}';

  final savedImage = await File(image.path).copy(
    p.join(directory.path, fileName),
  );

  if (!mounted) return;

  setState(() {
    selectedImage = savedImage.path;
  });
}

  // Open the deadline date picker.
  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Validate and return the new task to the Home screen.
void saveTask() {
  if (formKey.currentState!.validate()) {
    final task = Task(
      id: widget.existingTask?.id,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      deadline: selectedDate,
      color: selectedColor,
      img: selectedImage,
    );

    Navigator.pop(context, task);
  }
}

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingTask == null ? 'New Task' : 'Edit Task',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Task Details',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFC2185B),
                ),
              ),
              const SizedBox(height: 24),

              // Task title.
              TextFormField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  prefixIcon: const Icon(Icons.title),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Multiline task description.
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Deadline selection.
              const Text(
                'Deadline',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFFC2185B),
                  ),
                  title: Text(formatDate(selectedDate)),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: selectDate,
                ),
              ),
              const SizedBox(height: 24),

              // Task colour selection.
              const Text(
                'Task Colour',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(taskColors.length, (index) {
                  return ChoiceChip(
                    label: Text(colorNames[index]),
                    selected: selectedColor == taskColors[index],
                    backgroundColor: taskColors[index],
                    selectedColor: taskColors[index],
                    onSelected: (selected) {
                      setState(() {
                        selectedColor = taskColors[index];
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 32),

const Text(
  'Task Image',
  style: TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  ),
),
const SizedBox(height: 12),

Container(
  width: double.infinity,
  height: 200,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: const Color(0xFFF8BBD0),
    ),
  ),
  child: selectedImage == null
      ? const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              size: 48,
              color: Color(0xFFC2185B),
            ),
            SizedBox(height: 8),
            Text('No image selected'),
          ],
        )
      : ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(selectedImage!),
            fit: BoxFit.cover,
          ),
        ),
),

const SizedBox(height: 12),

Row(
  children: [
    Expanded(
      child: OutlinedButton.icon(
        onPressed: () => pickImage(ImageSource.gallery),
        icon: const Icon(Icons.photo_library),
        label: const Text('Gallery'),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: OutlinedButton.icon(
        onPressed: () => pickImage(ImageSource.camera),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Camera'),
      ),
    ),
  ],
),

if (selectedImage != null)
  Center(
    child: TextButton.icon(
      onPressed: () {
        setState(() {
          selectedImage = null;
        });
      },
      icon: const Icon(Icons.delete_outline),
      label: const Text('Remove Image'),
    ),
  ),

const SizedBox(height: 24),


              // Save button.
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC2185B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}