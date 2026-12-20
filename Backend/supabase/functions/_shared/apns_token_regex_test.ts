// APNs device tokens are variable length per Apple's docs. These tests pin
// the accepted window (32..100 bytes, hex, even length) on both wire
// boundaries that validate a token: /v1/push/register and the pgmq
// push_send payload.

import { assert, assertFalse } from '@std/assert';
import { APNS_TOKEN_REGEX } from './regex.ts';
import { PushRegisterRequest } from './validation.ts';
import { PushSendPayloadSchema } from '../pgmq-dispatch/push_send.ts';

const hex = (bytes: number) => 'ab'.repeat(bytes);

Deno.test("APNS_TOKEN_REGEX: accepts today's 32-byte token", () => {
  assert(APNS_TOKEN_REGEX.test(hex(32)));
  assert(APNS_TOKEN_REGEX.test('0123456789ABCDEF'.repeat(4)));
});

Deno.test('APNS_TOKEN_REGEX: accepts longer tokens up to 100 bytes', () => {
  assert(APNS_TOKEN_REGEX.test(hex(33)));
  assert(APNS_TOKEN_REGEX.test(hex(64)));
  assert(APNS_TOKEN_REGEX.test(hex(100)));
});

Deno.test('APNS_TOKEN_REGEX: rejects short, oversized, odd-length and non-hex', () => {
  assertFalse(APNS_TOKEN_REGEX.test(''));
  assertFalse(APNS_TOKEN_REGEX.test(hex(31)));
  assertFalse(APNS_TOKEN_REGEX.test(hex(101)));
  assertFalse(APNS_TOKEN_REGEX.test(hex(40) + 'a'));
  assertFalse(APNS_TOKEN_REGEX.test('zz'.repeat(32)));
  assertFalse(APNS_TOKEN_REGEX.test(hex(32) + '\n'));
});

const prefs = {
  import_completion: true,
  reactivation: false,
  cook_reminder: true,
  billing_grace: true,
};

Deno.test('PushRegisterRequest: accepts a 48-byte token', () => {
  const r = PushRegisterRequest.safeParse({
    apns_token: hex(48),
    environment: 'production',
    notification_prefs: prefs,
  });
  assert(r.success);
});

Deno.test('PushSendPayloadSchema: accepts a 48-byte token', () => {
  const r = PushSendPayloadSchema.safeParse({
    template: 'reactivation',
    title: 't',
    body: 'b',
    apns_token: hex(48),
    environment: 'sandbox',
  });
  assert(r.success);
});

Deno.test('PushSendPayloadSchema: still rejects a non-hex token', () => {
  const r = PushSendPayloadSchema.safeParse({
    template: 'reactivation',
    title: 't',
    body: 'b',
    apns_token: 'not-a-token',
    environment: 'sandbox',
  });
  assertFalse(r.success);
});
