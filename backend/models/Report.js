const mongoose = require('mongoose');

const reportSchema = new mongoose.Schema(
  {
    id: {
      type: Number,
      required: true,
      unique: true,
      index: true,
    },
    plage_id: {
      type: String,
      required: true,
      index: true,
    },
    type: {
      type: String,
      required: true,
      enum: ['Méduses', 'Propreté', 'Affluence', 'Drapeau rouge'],
    },
    niveau: {
      type: Number,
      required: true,
      min: 1,
      max: 5,
    },
    commentaire: {
      type: String,
      required: true,
      minlength: 10,
      maxlength: 200,
    },
    date_heure: {
      type: Date,
      required: true,
    },
    expire_le: {
      type: Date,
      required: true,
      index: true,
    },
  },
  {
    timestamps: true,
    collection: 'reports',
  }
);

reportSchema.index({ plage_id: 1, expire_le: 1 });

module.exports = mongoose.model('Report', reportSchema);
