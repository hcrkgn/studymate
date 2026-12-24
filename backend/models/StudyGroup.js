const mongoose = require('mongoose');

const VALID_COURSES = [
  'Programming',
  'Mathematics',
  'Engineering',
  'Languages',
];

const studyGroupSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Group title is required.'],
      trim: true,
      minlength: [3, 'Group title must be at least 3 characters.'],
      maxlength: [80, 'Group title cannot exceed 80 characters.'],
    },
    course: {
      type: String,
      required: [true, 'Course category is required.'],
      enum: {
        values: VALID_COURSES,
        message: 'Course must be one of: Programming, Mathematics, Engineering, Languages.',
      },
    },
    description: {
      type: String,
      required: [true, 'Description is required.'],
      trim: true,
      minlength: [10, 'Description must be at least 10 characters.'],
      maxlength: [600, 'Description cannot exceed 600 characters.'],
    },
    schedule: {
      type: String,
      required: [true, 'Schedule is required.'],
      trim: true,
      maxlength: [80, 'Schedule cannot exceed 80 characters.'],
    },
    location: {
      type: String,
      trim: true,
      default: 'Online',
      maxlength: [80, 'Location cannot exceed 80 characters.'],
    },
    maxMembers: {
      type: Number,
      required: [true, 'Maximum members is required.'],
      min: [2, 'Maximum members must be at least 2.'],
      max: [50, 'Maximum members cannot exceed 50.'],
      default: 5,
    },
    owner: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    members: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      },
    ],
  },
  {
    timestamps: true,
  }
);

studyGroupSchema.statics.VALID_COURSES = VALID_COURSES;

/**
 * Formats a StudyGroup document for API responses, including user-relative flags.
 */
studyGroupSchema.methods.toApiResponse = function (currentUserId = null) {
  const ownerObj = this.owner;
  const ownerId = ownerObj && ownerObj._id ? ownerObj._id.toString() : ownerObj.toString();
  const ownerName = ownerObj && ownerObj.name ? ownerObj.name : 'Unknown';

  const memberIds = (this.members || []).map((m) =>
    m && m._id ? m._id.toString() : m.toString()
  );

  const memberNames = (this.members || [])
    .filter((m) => m && typeof m === 'object' && m.name)
    .map((m) => ({
      id: m._id.toString(),
      name: m.name,
      department: m.department || '',
    }));

  const uid = currentUserId ? currentUserId.toString() : null;

  return {
    id: this._id.toString(),
    title: this.title,
    course: this.course,
    description: this.description,
    schedule: this.schedule,
    location: this.location || 'Online',
    maxMembers: this.maxMembers,
    memberCount: memberIds.length,
    ownerId,
    ownerName,
    memberIds,
    members: memberNames,
    isMember: uid ? memberIds.includes(uid) : false,
    isOwner: uid ? ownerId === uid : false,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model('StudyGroup', studyGroupSchema);
