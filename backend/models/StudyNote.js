const mongoose = require('mongoose');

const studyNoteSchema = new mongoose.Schema(
  {
    group: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'StudyGroup',
      required: true,
      index: true,
    },
    author: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    title: {
      type: String,
      required: [true, 'Note title is required.'],
      trim: true,
      minlength: [2, 'Note title must be at least 2 characters.'],
      maxlength: [100, 'Note title cannot exceed 100 characters.'],
    },
    content: {
      type: String,
      trim: true,
      default: '',
      maxlength: [500, 'Note content cannot exceed 500 characters.'],
    },
    isCompleted: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

studyNoteSchema.methods.toApiResponse = function () {
  const authorObj = this.author;
  const authorId = authorObj && authorObj._id ? authorObj._id.toString() : authorObj.toString();
  const authorName = authorObj && authorObj.name ? authorObj.name : 'Unknown';

  return {
    id: this._id.toString(),
    groupId: this.group.toString(),
    authorId,
    authorName,
    title: this.title,
    content: this.content || '',
    isCompleted: this.isCompleted,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model('StudyNote', studyNoteSchema);
