'use strict';

const form = document.getElementById('group-search');
const input = document.getElementById('uid-input');
const clearButton = document.getElementById('group-clear');
const promptPanel = document.getElementById('group-prompt');
const summary = document.getElementById('group-summary');
const message = document.getElementById('group-message');
const result = document.getElementById('group-result');
const list = document.getElementById('establishment-list');

let requestNumber = 0;

function el(tag, props, ...children) {
  const node = document.createElement(tag);
  for (const [key, value] of Object.entries(props || {})) {
    if (key === 'class') node.className = value;
    else node.setAttribute(key, value);
  }
  for (const child of children.flat()) {
    if (child == null) continue;
    node.append(child.nodeType ? child : document.createTextNode(String(child)));
  }
  return node;
}

function formatDate(value) {
  if (!value) return 'Not recorded';
  const [year, month, day] = value.split('-').map(Number);
  return new Date(Date.UTC(year, month - 1, day))
    .toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' });
}

function giasGroupLink(uid) {
  const link = document.getElementById('group-uid-link');
  link.href = 'https://www.get-information-schools.service.gov.uk/Groups/Group/Details/' + encodeURIComponent(uid);
  link.textContent = uid;
}

function showMessage(title, text) {
  document.getElementById('group-message-title').textContent = title;
  document.getElementById('group-message-text').textContent = text;
  message.hidden = false;
}

function addDetail(label, value) {
  const term = el('dt', {}, label);
  const description = el('dd', {}, value || 'Not recorded');
  document.getElementById('group-details').append(term, description);
}

function establishmentLink(urn, name) {
  return el('a', {
    href: 'https://www.get-information-schools.service.gov.uk/Establishments/Establishment/Details/' + encodeURIComponent(urn),
    target: '_blank',
    rel: 'noopener noreferrer',
  }, name);
}

function memberDetails(establishment) {
  const details = el('dl', { class: 'member-details' });
  const fields = [
    ['Address', establishment.address],
    ['Phase / type', establishment.phaseAndType],
    ['URN', establishmentLink(establishment.urn, String(establishment.urn))],
    ['UKPRN', establishment.ukprn],
    ['LAESTAB', establishment.laestab],
    ['Status', establishment.status],
    ['Local authority name', establishment.localAuthority],
    ['Joined date', formatDate(establishment.joinedDate)],
  ];
  for (const [label, value] of fields) {
    details.append(el('dt', {}, label), el('dd', {}, value || 'Not recorded'));
  }
  return details;
}

function renderEstablishments(establishments) {
  list.replaceChildren();
  for (const establishment of establishments) {
    const details = el('details', { class: 'establishment-item', name: 'group-establishment' });
    const summaryNode = el('summary', {}, el('span', { class: 'establishment-name' }, establishment.name));
    details.append(summaryNode, memberDetails(establishment));
    details.addEventListener('toggle', () => {
      if (!details.open) return;
      for (const sibling of list.querySelectorAll('details.establishment-item')) {
        if (sibling !== details) sibling.open = false;
      }
    });
    list.append(details);
  }
}

function render(group) {
  message.hidden = true;
  result.hidden = true;
  summary.hidden = true;
  promptPanel.hidden = Boolean(group);
  if (!group) return;

  if (group.error) {
    showMessage('Something went wrong', group.error);
    return;
  }
  if (!group.found) {
    showMessage('Group not found', 'No group was found for UID ' + group.uid + '. Check the number and try again.');
    return;
  }

  const profile = group.group;
  document.getElementById('group-name').textContent = profile.name;
  giasGroupLink(profile.uid);
  const details = document.getElementById('group-details');
  details.replaceChildren();
  addDetail('Address', profile.address);
  addDetail('Group identifier (ID)', profile.groupId);
  addDetail('Company number', profile.companiesHouseNumber);
  addDetail('UKPRN', profile.ukprn);
  addDetail('Group type', profile.groupType);
  addDetail('Incorporated on (open date)', formatDate(profile.openDate));

  renderEstablishments(group.establishments || []);
  document.getElementById('establishment-heading').textContent =
    'Establishments (' + (group.establishments || []).length + ')';
  summary.textContent = 'Showing ' + (group.establishments || []).length + ' establishments for ' + profile.name;
  summary.hidden = false;
  result.hidden = false;
}

async function load(uid = input.value.trim()) {
  const mine = ++requestNumber;
  clearButton.hidden = !input.value.trim();
  const url = new URL(window.location.href);
  if (uid) url.searchParams.set('uid', uid); else url.searchParams.delete('uid');
  window.history.replaceState(null, '', url);
  if (!uid) {
    render(null);
    return;
  }
  if (!/^[0-9]{1,20}$/.test(uid)) {
    render({ error: 'Enter a numeric group UID of up to 20 digits.' });
    return;
  }

  try {
    const response = await fetch('/api/group?uid=' + encodeURIComponent(uid));
    const body = await response.json();
    if (mine !== requestNumber) return;
    render(response.ok ? body : { error: body.error || ('The server returned ' + response.status + '.') });
  } catch {
    if (mine !== requestNumber) return;
    render({ error: 'Could not reach the group service. Is it still running?' });
  }
}

input.addEventListener('input', () => {
  input.value = input.value.replace(/[^0-9]/g, '');
  clearButton.hidden = input.value === '';
});
form.addEventListener('submit', event => {
  event.preventDefault();
  load();
});
clearButton.addEventListener('click', () => {
  input.value = '';
  load();
  input.focus();
});

const initialUid = new URLSearchParams(window.location.search).get('uid');
if (initialUid) {
  input.value = initialUid.replace(/[^0-9]/g, '');
  load();
} else {
  render(null);
}
