require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const connectDB = require('./config/db');
const User = require('./models/User');
const StudyGroup = require('./models/StudyGroup');
const StudyNote = require('./models/StudyNote');

async function seed() {
  try {
    await connectDB();

    const existingGroups = await StudyGroup.countDocuments();
    if (existingGroups > 0) {
      console.log(`Database already has ${existingGroups} study groups. Skipping seed.`);
      await mongoose.disconnect();
      return;
    }

    // Create two sample student accounts for testing & live demo
    let alice = await User.findOne({ email: 'demo@studymate.app' });
    if (!alice) {
      alice = await User.create({
        name: 'Ayse Yilmaz',
        email: 'demo@studymate.app',
        passwordHash: await bcrypt.hash('Demo1234', 10),
        department: 'Computer Engineering',
        role: 'student',
      });
    }

    let bob = await User.findOne({ email: 'mehmet@studymate.app' });
    if (!bob) {
      bob = await User.create({
        name: 'Mehmet Demir',
        email: 'mehmet@studymate.app',
        passwordHash: await bcrypt.hash('Demo1234', 10),
        department: 'Software Engineering',
        role: 'student',
      });
    }

    const flutterGroup = await StudyGroup.create({
      title: 'Flutter Beginners',
      course: 'Programming',
      description: 'A friendly group for students learning Flutter and Dart together.',
      schedule: 'Monday - 18:00',
      location: 'Online (Discord)',
      maxMembers: 6,
      owner: alice._id,
      members: [alice._id, bob._id],
    });

    const dsGroup = await StudyGroup.create({
      title: 'Data Structures',
      course: 'Programming',
      description: 'We study algorithms, linked lists, trees and other data structures.',
      schedule: 'Tuesday - 17:00',
      location: 'Engineering Library B2',
      maxMembers: 5,
      owner: bob._id,
      members: [bob._id, alice._id],
    });

    await StudyGroup.create({
      title: 'Calculus Study Group',
      course: 'Mathematics',
      description: 'Practice calculus problems and prepare for upcoming exams together.',
      schedule: 'Wednesday - 16:00',
      location: 'Room A-204',
      maxMembers: 5,
      owner: bob._id,
      members: [bob._id],
    });

    await StudyGroup.create({
      title: 'Computer Networks',
      course: 'Engineering',
      description: 'Review networking concepts, TCP/IP layers, and solve practice questions.',
      schedule: 'Friday - 15:00',
      location: 'Online (Zoom)',
      maxMembers: 6,
      owner: alice._id,
      members: [alice._id],
    });

    await StudyNote.create([
      {
        group: flutterGroup._id,
        author: alice._id,
        title: 'Review StatefulWidget vs StatelessWidget',
        content: 'Read Flutter official docs before Monday meetup.',
        isCompleted: true,
      },
      {
        group: flutterGroup._id,
        author: bob._id,
        title: 'Practice REST API & JSON parsing',
        content: 'Bring questions about Future, async/await and http package.',
        isCompleted: false,
      },
      {
        group: dsGroup._id,
        author: bob._id,
        title: 'Binary Search Tree exercises',
        content: 'Solve insertion and traversal problems from Chapter 5.',
        isCompleted: false,
      },
    ]);

    console.log('Seed completed successfully!');
    console.log('Demo account 1: demo@studymate.app / Demo1234');
    console.log('Demo account 2: mehmet@studymate.app / Demo1234');
    await mongoose.disconnect();
  } catch (err) {
    console.error('Seed failed:', err.message);
    process.exit(1);
  }
}

seed();
