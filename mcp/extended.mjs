import assert from 'node:assert/strict';
import {Client} from '@modelcontextprotocol/sdk/client/index.js';
import {StreamableHTTPClientTransport} from '@modelcontextprotocol/sdk/client/streamableHttp.js';

// Start with one prepared iOS session in NATIVE_APP, on Roam's extended search screen.
const client = new Client({name: 'roam-extended', version: '1'});
const endpoint = new URL(process.env.MCP_URL || 'http://127.0.0.1:19237/mcp');
assert.equal(endpoint.hostname, '127.0.0.1');
const fixtures = ['zzdemo', 'kawa', 'Demo Birch', 'badmail', 'birch@example.invalid', '7391'];
let responses = 0;
let screen;

async function call(args) {
  const name = args.steps ? 'appium_agent_actions' : 'appium_agent_snapshot';
  const result = await client.callTool({name, arguments: args});
  responses++;
  const body = JSON.stringify(result);
  for (const [index, value] of fixtures.entries()) {
    assert(!body.includes(value), 'Response echoed fixture ' + (index + 1));
  }
  assert(!result.isError, name + ' failed');
  return JSON.parse(result.content[0].text);
}

function expect(label) {
  assert(screen.text?.includes(label), 'Missing status ' + label);
  console.log('PASS', label);
}

async function act(label, text, replace = false) {
  const ref = screen.rows.findIndex(row => row[1] === label);
  assert(ref >= 0, 'Missing control ' + label);
  const steps = replace ? [{action: 'clear', ref}] : [];
  steps.push(text ? {action: 'type', ref, text} : {action: 'tap', ref});
  const result = await call({snapshot: screen.snapshot, steps});
  assert.equal(result.completed, steps.length, 'Incomplete action on ' + label);
  // Refresh refs after every interaction. Action feedback can include a status
  // outside the three labels returned by the next full snapshot.
  screen = await call({includeText: true});
  screen.text = [...(screen.text || []), ...(result.text || [])];
}

try {
  await client.connect(new StreamableHTTPClientTransport(endpoint));
  screen = await call({includeText: true});
  expect('Find a day trip');
  await act('Destination', fixtures[0]);
  await act('Search');
  expect('No trips found.');
  await act('Destination', fixtures[1], true);
  await act('Search');
  assert(!screen.rows.some(row => ['Nikko', 'Hakone'].includes(row[1])), 'Unfiltered results');
  await act('Lake Kawaguchi');
  await act('08:30 Express');
  await act('Review');
  expect('Enter a traveler name.');
  await act('Traveler name', fixtures[2]);
  await act('Email', fixtures[3]);
  await act('Review');
  expect('Enter a valid email address.');
  await act('Email', fixtures[4], true);
  await act('Review');
  expect('Enter a four-digit demo PIN.');
  await act('Demo PIN', fixtures[5]);
  await act('Review');
  await act('Confirm trip');
  expect('Trip booked!');
  await act('Start over');
  expect('Find a day trip');
  console.log('Checked', responses, 'MCP responses for exact fixture strings.');
} finally {
  await client.close();
}
