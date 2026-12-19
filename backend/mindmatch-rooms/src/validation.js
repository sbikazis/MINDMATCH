export const ROOM_CODE_ALPHABET = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
export const ROOM_CODE_PATTERN = /^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{10}$/;
export const MAX_ROOM_PARTICIPANTS = 100;
export const ROOM_TTL_MS = 24 * 60 * 60 * 1000;
export const MAX_MESSAGE_BYTES = 32 * 1024;

export function validateRoomCode(value) {
  return typeof value === "string" && ROOM_CODE_PATTERN.test(value);
}

export function validateCreatePayload(value) {
  if (!value || typeof value !== "object" || Array.isArray(value)) return false;
  const { questionIds, hostAnswers } = value;
  if (!Array.isArray(questionIds) || ![7, 14, 28, 50].includes(questionIds.length)) return false;
  if (!questionIds.every((id) => typeof id === "string" && id.trim().length > 0 && id.length <= 96)) return false;
  if (new Set(questionIds).size !== questionIds.length) return false;
  // New simultaneous rounds omit host answers. The optional array remains
  // accepted only for compatibility with already-installed legacy clients.
  if (hostAnswers === undefined) return true;
  return Array.isArray(hostAnswers) &&
    hostAnswers.length === questionIds.length &&
    hostAnswers.every((answer) => Number.isInteger(answer) && answer >= 0 && answer <= 3);
}

export function normalizeParticipantName(value) {
  if (typeof value !== "string") return null;
  const name = value.trim().normalize("NFC");
  if (!name || [...name].length > 32 || /[\u0000-\u001f\u007f]/u.test(name)) return null;
  return name;
}

export function validateAnswerSubmission(value, expectedQuestionIds) {
  if (!value || typeof value !== "object" || Array.isArray(value)) return false;
  const { questionIds, answers } = value;
  if (!Array.isArray(questionIds) || !Array.isArray(answers)) return false;
  if (questionIds.length !== expectedQuestionIds.length || answers.length !== expectedQuestionIds.length) return false;
  if (!questionIds.every((id, index) => id === expectedQuestionIds[index])) return false;
  return answers.every((answer) => Number.isInteger(answer) && answer >= 0 && answer <= 3);
}

export function calculateMatchPercent(hostAnswers, participantAnswers) {
  if (!Array.isArray(hostAnswers) || !Array.isArray(participantAnswers) ||
      hostAnswers.length === 0 || hostAnswers.length !== participantAnswers.length) {
    throw new TypeError("Answer sets must have the same non-zero length.");
  }
  let matches = 0;
  for (let i = 0; i < hostAnswers.length; i += 1) {
    if (hostAnswers[i] === participantAnswers[i]) matches += 1;
  }
  return Math.round((matches / hostAnswers.length) * 100);
}

export function generateRoomCode(randomBytes) {
  if (!(randomBytes instanceof Uint8Array) || randomBytes.length < 10) {
    throw new TypeError("At least ten random bytes are required.");
  }
  return Array.from(randomBytes.slice(0, 10), (byte) =>
    ROOM_CODE_ALPHABET[byte % ROOM_CODE_ALPHABET.length]
  ).join("");
}
