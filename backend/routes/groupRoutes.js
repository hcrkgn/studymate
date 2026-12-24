const express = require('express');
const StudyGroup = require('../models/StudyGroup');
const StudyNote = require('../models/StudyNote');
const { protect, optionalAuth } = require('../middleware/auth');

const router = express.Router();

// Escape regex special characters to prevent ReDoS on search input
function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function isOwnerOrAdmin(group, user) {
  const ownerId = group.owner._id ? group.owner._id.toString() : group.owner.toString();
  return ownerId === user._id.toString() || user.role === 'admin';
}

function isGroupMember(group, user) {
  const uid = user._id.toString();
  return group.members.some((m) => (m._id ? m._id.toString() : m.toString()) === uid);
}

// GET /api/groups?course=Programming&search=flutter&mine=true&joined=true
router.get('/', optionalAuth, async (req, res, next) => {
  try {
    const { course, search, mine, joined } = req.query;
    const filter = {};

    if (course && course !== 'All') {
      filter.course = course;
    }

    if (search && search.toString().trim().length > 0) {
      const safeRegex = new RegExp(escapeRegex(search.toString().trim()), 'i');
      filter.$or = [
        { title: safeRegex },
        { course: safeRegex },
        { description: safeRegex },
        { location: safeRegex },
      ];
    }

    if (mine === 'true') {
      if (!req.user) {
        return res.status(401).json({ message: 'Login required to view your groups.' });
      }
      filter.owner = req.user._id;
    }

    if (joined === 'true') {
      if (!req.user) {
        return res.status(401).json({ message: 'Login required to view joined groups.' });
      }
      filter.members = req.user._id;
    }

    const groups = await StudyGroup.find(filter)
      .populate('owner', 'name department')
      .populate('members', 'name department')
      .sort({ createdAt: -1 });

    const currentUserId = req.user ? req.user._id : null;

    res.json({
      groups: groups.map((g) => g.toApiResponse(currentUserId)),
    });
  } catch (err) {
    next(err);
  }
});

// GET /api/groups/:id
router.get('/:id', optionalAuth, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id)
      .populate('owner', 'name department')
      .populate('members', 'name department');

    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    const currentUserId = req.user ? req.user._id : null;
    res.json({
      group: group.toApiResponse(currentUserId),
    });
  } catch (err) {
    next(err);
  }
});

// POST /api/groups (protected)
router.post('/', protect, async (req, res, next) => {
  try {
    const { title, course, description, schedule, location, maxMembers } = req.body;

    const parsedMax = Number(maxMembers ?? 5);
    if (!Number.isInteger(parsedMax) || parsedMax < 2 || parsedMax > 50) {
      return res.status(400).json({
        message: 'Maximum members must be an integer between 2 and 50.',
      });
    }

    const group = await StudyGroup.create({
      title,
      course,
      description,
      schedule,
      location: location ? location.toString().trim() : 'Online',
      maxMembers: parsedMax,
      owner: req.user._id,
      members: [req.user._id], // Creator automatically joins the group
    });

    await group.populate('owner', 'name department');
    await group.populate('members', 'name department');

    res.status(201).json({
      group: group.toApiResponse(req.user._id),
    });
  } catch (err) {
    next(err);
  }
});

// PUT /api/groups/:id (protected - owner or admin only)
router.put('/:id', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    // Server-side authorization check
    if (!isOwnerOrAdmin(group, req.user)) {
      return res.status(403).json({
        message: 'You do not have permission to edit this study group.',
      });
    }

    const { title, course, description, schedule, location, maxMembers } = req.body;

    if (maxMembers !== undefined) {
      const parsedMax = Number(maxMembers);
      if (!Number.isInteger(parsedMax) || parsedMax < 2 || parsedMax > 50) {
        return res.status(400).json({
          message: 'Maximum members must be an integer between 2 and 50.',
        });
      }
      if (parsedMax < group.members.length) {
        return res.status(400).json({
          message: `Maximum members cannot be less than current members (${group.members.length}).`,
        });
      }
      group.maxMembers = parsedMax;
    }

    if (title !== undefined) group.title = title;
    if (course !== undefined) group.course = course;
    if (description !== undefined) group.description = description;
    if (schedule !== undefined) group.schedule = schedule;
    if (location !== undefined) group.location = location.toString().trim() || 'Online';

    await group.save();
    await group.populate('owner', 'name department');
    await group.populate('members', 'name department');

    res.json({
      group: group.toApiResponse(req.user._id),
    });
  } catch (err) {
    next(err);
  }
});

// DELETE /api/groups/:id (protected - owner or admin only)
router.delete('/:id', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    // Server-side authorization check
    if (!isOwnerOrAdmin(group, req.user)) {
      return res.status(403).json({
        message: 'You do not have permission to delete this study group.',
      });
    }

    await StudyNote.deleteMany({ group: group._id });
    await group.deleteOne();

    res.json({ message: 'Study group deleted successfully.' });
  } catch (err) {
    next(err);
  }
});

// POST /api/groups/:id/toggle-join (protected)
router.post('/:id/toggle-join', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    const uid = req.user._id.toString();
    const isOwner = group.owner.toString() === uid;
    const isMember = group.members.some((m) => m.toString() === uid);

    if (isMember) {
      if (isOwner) {
        return res.status(400).json({
          message: 'Group owners cannot leave their own group. You can edit or delete it instead.',
        });
      }
      group.members = group.members.filter((m) => m.toString() !== uid);
    } else {
      if (group.members.length >= group.maxMembers) {
        return res.status(400).json({
          message: 'This study group is already full.',
        });
      }
      group.members.push(req.user._id);
    }

    await group.save();
    await group.populate('owner', 'name department');
    await group.populate('members', 'name department');

    res.json({
      group: group.toApiResponse(req.user._id),
    });
  } catch (err) {
    next(err);
  }
});

// ---------------- STUDY NOTES / TASKS (Nested CRUD) ----------------

// GET /api/groups/:id/notes (protected)
router.get('/:id/notes', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    const notes = await StudyNote.find({ group: group._id })
      .populate('author', 'name')
      .sort({ isCompleted: 1, createdAt: -1 });

    res.json({
      notes: notes.map((n) => n.toApiResponse()),
    });
  } catch (err) {
    next(err);
  }
});

// POST /api/groups/:id/notes (protected - members/owner/admin only)
router.post('/:id/notes', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    if (!isGroupMember(group, req.user) && !isOwnerOrAdmin(group, req.user)) {
      return res.status(403).json({
        message: 'Join this group first to add study notes.',
      });
    }

    const { title, content } = req.body;
    const note = await StudyNote.create({
      group: group._id,
      author: req.user._id,
      title,
      content: content ? content.toString().trim() : '',
    });

    await note.populate('author', 'name');

    res.status(201).json({
      note: note.toApiResponse(),
    });
  } catch (err) {
    next(err);
  }
});

// PATCH /api/groups/:id/notes/:noteId (protected - members/owner/admin)
router.patch('/:id/notes/:noteId', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    if (!isGroupMember(group, req.user) && !isOwnerOrAdmin(group, req.user)) {
      return res.status(403).json({
        message: 'Only group members can update study notes.',
      });
    }

    const note = await StudyNote.findOne({ _id: req.params.noteId, group: group._id });
    if (!note) {
      return res.status(404).json({ message: 'Study note not found.' });
    }

    const { title, content, isCompleted } = req.body;
    if (title !== undefined) note.title = title;
    if (content !== undefined) note.content = content;
    if (typeof isCompleted === 'boolean') note.isCompleted = isCompleted;

    await note.save();
    await note.populate('author', 'name');

    res.json({
      note: note.toApiResponse(),
    });
  } catch (err) {
    next(err);
  }
});

// DELETE /api/groups/:id/notes/:noteId (protected - author, owner, or admin)
router.delete('/:id/notes/:noteId', protect, async (req, res, next) => {
  try {
    const group = await StudyGroup.findById(req.params.id);
    if (!group) {
      return res.status(404).json({ message: 'Study group not found.' });
    }

    const note = await StudyNote.findOne({ _id: req.params.noteId, group: group._id });
    if (!note) {
      return res.status(404).json({ message: 'Study note not found.' });
    }

    const isAuthor = note.author.toString() === req.user._id.toString();
    if (!isAuthor && !isOwnerOrAdmin(group, req.user)) {
      return res.status(403).json({
        message: 'Only the note author or group owner can delete this note.',
      });
    }

    await note.deleteOne();
    res.json({ message: 'Study note deleted.' });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
