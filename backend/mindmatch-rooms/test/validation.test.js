import test from "node:test";
import assert from "node:assert/strict";
import {
  calculateMatchPercent,
  generateRoomCode,
  normalizeParticipantName,
  ROOM_CODE_ALPHABET,
  validateAnswerSubmission,
  validateCreatePayload,
  validateRoomCode,
} from "../src/validation.js";

const ids = Array.from({ length: 7 }, (_, index) => `question-${index + 1}`);
const answers = [0, 1, 2, 3, 0, 1, 2];

test("accepts valid 7, 14, 28, and 50 question room payloads", () => {
  for (const count of [7, 14, 28, 50]) {
    assert.equal(validateCreatePayload({
      questionIds: Array.from({ length: count }, (_, index) => `q-${index}`),
      hostAnswers: Array.from({ length: count }, (_, index) => index % 4),
    }), true);
  }
  assert.equal(validateCreatePayload({ questionIds: ids, hostAnswers: answers.slice(1) }), false);
  assert.equal(validateCreatePayload({ questionIds: [...ids, ids[0]], hostAnswers: [...answers, 0] }), false);
  assert.equal(validateCreatePayload({ questionIds: ids, hostAnswers: [0, 1, 2, 3, 4, 1, 2] }), false);
});

test("accepts simultaneous room creation without pre-submitted host answers", () => {
  for (const count of [7, 14, 28, 50]) {
    assert.equal(validateCreatePayload({
      questionIds: Array.from({ length: count }, (_, index) => `live-q-${index}`),
    }), true);
  }
});

test("room codes use ten characters from the unambiguous alphabet", () => {
  const code = generateRoomCode(new Uint8Array(10).fill(17));
  assert.equal(code.length, 10);
  assert.equal([...code].every((character) => ROOM_CODE_ALPHABET.includes(character)), true);
  assert.equal(validateRoomCode(code), true);
  assert.equal(validateRoomCode("IIIIIIIIII"), false);
  assert.equal(validateRoomCode("short"), false);
});

test("names are trimmed, normalized, bounded, and reject control characters", () => {
  assert.equal(normalizeParticipantName("  Alex  "), "Alex");
  assert.equal(normalizeParticipantName("   "), null);
  assert.equal(normalizeParticipantName("x".repeat(33)), null);
  assert.equal(normalizeParticipantName("bad\nname"), null);
});

test("answer submissions require exact question ID order and valid answer values", () => {
  assert.equal(validateAnswerSubmission({ questionIds: ids, answers }, ids), true);
  assert.equal(validateAnswerSubmission({ questionIds: [...ids].reverse(), answers }, ids), false);
  assert.equal(validateAnswerSubmission({ questionIds: ids, answers: [0, 1, 2, 3, 4, 1, 2] }, ids), false);
  assert.equal(validateAnswerSubmission({ questionIds: ids.slice(1), answers: answers.slice(1) }, ids), false);
});

test("server scoring matches Flutter's rounded percentage behavior", () => {
  assert.equal(calculateMatchPercent([0, 1, 2, 3, 0, 1, 2], [0, 1, 2, 3, 0, 1, 3]), 86);
  assert.equal(calculateMatchPercent([0, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1]), 0);
  assert.throws(() => calculateMatchPercent([], []), TypeError);
});
