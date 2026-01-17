// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// import 'app_controller.dart';
//
// class DashboardView extends StatelessWidget {
//   final AppController controller;
//
//   DashboardView({required this.controller});
//
//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           _buildPomodoroTimer(),
//           const SizedBox(height: 20),
//           _buildMotivationalBanner(),
//           const SizedBox(height: 20),
//           _buildImportantTasks(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPomodoroTimer() {
//     return Container(
//       padding: const EdgeInsets.all(16.0),
//       decoration: BoxDecoration(
//         color: Colors.grey[800],
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         children: [
//           const Text("Reverse Timer",
//               style: TextStyle(fontSize: 20, color: Colors.white)),
//           ValueListenableBuilder<int>(
//             valueListenable: widget.controller.elapsedSeconds,
//             builder: (context, elapsedSeconds, child) {
//               final minutes = elapsedSeconds ~/ 60;
//               final seconds = elapsedSeconds % 60;
//               return Text(
//                 '$minutes:${seconds.toString().padLeft(2, '0')}',
//                 style: const TextStyle(
//                     fontSize: 48,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white),
//               );
//             },
//           ),
//           const SizedBox(height: 10),
//           ValueListenableBuilder<bool>(
//             valueListenable: widget.controller.isRunning,
//             builder: (context, isRunning, child) {
//               return Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ElevatedButton(
//                     onPressed: isRunning
//                         ? widget.controller.pauseTimer
//                         : widget.controller.startTimer,
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//                     child: Text(isRunning ? "Pause" : "Start"),
//                   ),
//                   const SizedBox(width: 10),
//                   ElevatedButton(
//                     onPressed: widget.controller.resetTimer,
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                     child: const Text("Reset"),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMotivationalBanner() {
//     return ValueListenableBuilder<String>(
//       valueListenable: widget.controller.motivationalBanner,
//       builder: (context, bannerText, child) {
//         return Container(
//           padding: const EdgeInsets.all(16.0),
//           decoration: BoxDecoration(
//             color: Colors.grey[800],
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Column(
//             children: [
//               Text(
//                 bannerText,
//                 style: const TextStyle(fontSize: 18, color: Colors.white),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 10),
//               ElevatedButton(
//                 onPressed: () => _showEditBannerDialog(context),
//                 child: const Text("Edit Banner"),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//   Widget _buildImportantTasks() {
//     return ValueListenableBuilder<List<Task>>(
//       valueListenable: controller.tasks,
//       builder: (context, tasks, child) {
//         final importantTasks = tasks.where((task) => task.isImportant).toList();
//
//         if (importantTasks.isEmpty) {
//           return const Text(
//             "No important tasks",
//             style: TextStyle(fontSize: 16, color: Colors.white),
//             textAlign: TextAlign.center,
//           );
//         }
//
//         return ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: importantTasks.length,
//           itemBuilder: (context, index) {
//             final task = importantTasks[index];
//             return ListTile(
//               title: Text(
//                 task.title,
//                 style: TextStyle(
//                   color: task.isCompleted ? Colors.grey : Colors.white,
//                   decoration: task.isCompleted ? TextDecoration.lineThrough : null,
//                 ),
//               ),
//               trailing: IconButton(
//                 icon: const Icon(Icons.star, color: Colors.yellow),
//                 onPressed: () {
//                   controller.unmarkTaskAsImportant(task);
//                 },
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   void _showEditBannerDialog(BuildContext context) {
//     final TextEditingController textController = TextEditingController(
//       text: widget.controller.motivationalBanner.value,
//     );
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("Edit Motivational Banner"),
//           content: TextField(
//             controller: textController,
//             decoration: const InputDecoration(hintText: "Enter new banner text"),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text("Cancel"),
//             ),
//             TextButton(
//               onPressed: () {
//                 widget.controller.motivationalBanner.value = textController.text;
//                 widget.controller.saveBanner();
//                 Navigator.of(context).pop();
//               },
//               child: const Text("Save"),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }