import 'package:flutter/material.dart';
import 'package:habit_tracker/components/my_drawer.dart';
import 'package:habit_tracker/components/my_habit_tile.dart';
import 'package:habit_tracker/components/my_heat_map.dart';
import 'package:habit_tracker/database/habit_database.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/util/habit_util.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  
  @override
  void initState() {
    super.initState(); 

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // read existing habits on app startup
      Provider.of<HabitDatabase>(context, listen: false).readHabits();
    });
  }

  // text controller
  final TextEditingController textController = TextEditingController();

  // create new habit
  void createNewHabit(){
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            hintText: "Create a new habit"
          ),
        ),
        actions: [
          MaterialButton(
            onPressed: () {
              // get the new habit name
              String newHabitName = textController.text;

              // save to db
              context.read<HabitDatabase>().addHabit(newHabitName);

              // pop box
              Navigator.pop(context);

              // clear controller
              textController.clear();
            },
            child: Text("Save"),
          ),

          // cancle button
          MaterialButton(
            onPressed: (){
              // pop box
              Navigator.pop(context);

              // clear contoller
              textController.clear();
            },
            child: Text("Cancle"),
          )
        ],
      )
    );
  }

  // check habit on & off

  void checkHabitOnOff(bool? value, Habit habit){
    // update habit completion status
    if(value != null){
      context.read<HabitDatabase>().updateHabitCompletion(habit.id, value);
    }
  }

  // edit habit box
  void editHabitBox(Habit habit){
    // set the controller's text to the habit's current name
    textController.text = habit.name;

    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
        ),
        actions: [
          // save button
           MaterialButton(
            onPressed: () {
              // get the new habit name
              String newHabitName = textController.text;

              // save to db
              context.read<HabitDatabase>().updateHabitName(habit.id, newHabitName);

              // pop box
              Navigator.pop(context);

              // clear controller
              textController.clear();
            },
            child: Text("Save"),
          ),

          // cancle button
          MaterialButton(
            onPressed: (){
              // pop box
              Navigator.pop(context);

              // clear controller
              textController.clear();
            },
            child: const Text("Cancle"),
          )
        ],
      )
    );
  }

  // delete habit box
  void deleteHabitBox(Habit habit){
    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text("Are you sure you want to delete?"),
        actions: [
          // delete button
           MaterialButton(
            onPressed: () {

              // save to db
              context.read<HabitDatabase>().deleteHabit(habit.id);

              // pop box
              Navigator.pop(context);
            },
            child: Text("Delete"),
          ),

          // cancle button
          MaterialButton(
            onPressed: (){
              // pop box
              Navigator.pop(context);
            },
            child: const Text("Cancle"),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      drawer: const MyDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewHabit,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        child: Icon(
          Icons.add,
          color: Theme.of(context).colorScheme.inversePrimary
        ),
      ),
      body: ListView(
        children: [
          // H E A T M A P
          _buildHeatMap(),

          // H A B I T M A P
          _bodyHabitList()
        ],
      ),
    );
  }

  // build heat map
  Widget _buildHeatMap(){
    // habit database
    final habitDatabase = context.watch<HabitDatabase>();

    // current Habit
    List<Habit> currentHabits = habitDatabase.currentHabits;

    // return heat map ui
    return FutureBuilder<DateTime?>(
      future: habitDatabase.getFirstLaunchDateTime(),
      builder: (context, snapshot) {
        // once data is availabe -> build heatmap
        if(snapshot.hasData){
          return MyHeatMap(
            startDate: snapshot.data!,
            datasets: prepHeatMapDataset(currentHabits)
          );
        }

        // handle case where no data is returned
        else {
          return Container();
        }
      },
    );
  }

  // build habit list
  Widget _bodyHabitList(){
    // habit db
    final habitDatabase = context.watch<HabitDatabase>();

    // current habits
    List<Habit> currentHabits = habitDatabase.currentHabits;
    
    // return list of Habit UI
    return ListView.builder(
      itemCount: currentHabits.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        // get each habit
        final habit = currentHabits[index];

        // check if the habit is completed
        bool isCompletedToday = isHabitCompletedToday(habit.complete);

        // return habit tile ui
        return MyHabitTile(
          text: habit.name, 
          isCompleted: isCompletedToday, 
          onChage: (value) => checkHabitOnOff(value, habit),
          editHabit: (context) => editHabitBox(habit),
          deleteHabit: (context) => deleteHabitBox(habit),
        );
      }
    );
  }
}