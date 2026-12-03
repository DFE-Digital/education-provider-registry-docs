'use strict';

const PATTERNS = [
  ['Succession', '#1d70b8'],
  ['Merge', '#b85c00'],
  ['Amalgamation', '#6f3c97'],
  ['Split', '#00706b'],
  ['Spin-out', '#a8326b'],
  ['Transfer between continuing establishments', '#4c2c92'],
  ['Complex reorganisation', '#383f43'],
];
const PAIR_ONLY = 'Pair without a reorganisation';
const COLOUR = Object.assign(Object.fromEntries(PATTERNS), { [PAIR_ONLY]: '#505a5f' });
const OUTCOME_CLASS = { Closed: 'closed', Predecessor: 'closed', Opened: 'opened', Successor: 'opened', Recipient: 'opened', Continued: 'continued', Origin: 'continued' };
const OUTCOME_COLOUR = { closed: '#505a5f', opened: '#1d70b8', continued: '#00703c', associated: '#505a5f' };

const input = document.getElementById('urn-input');
const clearButton = document.getElementById('clear');
const connectedBox = document.getElementById('connected-input');
const promptPanel = document.getElementById('prompt');
const summary = document.getElementById('summary');
const message = document.getElementById('message');
const timeline = document.getElementById('timeline');
const legend = document.getElementById('legend');

let data = null;
let requestNumber = 0;

function urnLinks(value) {
  const fragment = document.createDocumentFragment();
  const text = String(value);
  let offset = 0;
  for (const match of text.matchAll(/\b\d{6}\b/g)) {
    fragment.append(document.createTextNode(text.slice(offset, match.index)));
    const link = document.createElement('a');
    link.href = 'https://www.get-information-schools.service.gov.uk/Establishments/Establishment/Details/' + match[0];
    link.textContent = match[0];
    link.className = 'urn-link';
    fragment.append(link);
    offset = match.index + match[0].length;
  }
  fragment.append(document.createTextNode(text.slice(offset)));
  return fragment;
}

function el(tag, props, ...children) {
  const node = document.createElement(tag);
  for (const [key, value] of Object.entries(props || {})) {
    if (key === 'class') node.className = value;
    else if (key === 'style') node.style.cssText = value;
    else if (key.startsWith('on')) node.addEventListener(key.slice(2), value);
    else node.setAttribute(key, value);
  }
  for (const child of children.flat()) {
    if (child == null) continue;
    node.append(child.nodeType ? child : urnLinks(child));
  }
  return node;
}

function patternOf(item) {
  return item.pattern || PAIR_ONLY;
}

function formatDate(iso) {
  const [y, m, d] = iso.split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, d)).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' });
}

function plural(n, word) {
  return n + ' ' + word + (n === 1 ? '' : 's');
}

function showMessage(title, text) {
  document.getElementById('message-title').textContent = title;
  document.getElementById('message-text').replaceChildren(urnLinks(text));
  message.hidden = false;
}

function arrowSvg() {
  const ns = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('width', '24'); svg.setAttribute('height', '16'); svg.setAttribute('viewBox', '0 0 24 16'); svg.setAttribute('aria-hidden', 'true');
  const path = document.createElementNS(ns, 'path');
  path.setAttribute('d', 'M2 8h18M15 3l5 5-5 5');
  path.setAttribute('fill', 'none'); path.setAttribute('stroke', '#0b0c0c'); path.setAttribute('stroke-width', '2');
  path.setAttribute('stroke-linecap', 'round'); path.setAttribute('stroke-linejoin', 'round');
  svg.append(path);
  return svg;
}

function personBox(p, item) {
  const cls = item.kind === 'association' ? 'associated' : OUTCOME_CLASS[p.outcome] || 'opened';
  const roles = [];
  if (item.pairs.some(pair => pair.kind === 'succession' && pair.fromUrn === p.urn) && p.outcome !== 'Predecessor') roles.push('Predecessor');
  if (item.pairs.some(pair => pair.kind === 'succession' && pair.toUrn === p.urn) && p.outcome !== 'Successor') roles.push('Successor');
  if (item.pairs.some(pair => pair.kind === 'transfer' && pair.fromUrn === p.urn) && p.outcome !== 'Origin') roles.push('Origin');
  if (item.pairs.some(pair => pair.kind === 'transfer' && pair.toUrn === p.urn) && p.outcome !== 'Recipient') roles.push('Recipient');
  const tag = [...roles, p.outcome,
    p.status && p.status.toLowerCase() !== p.outcome.toLowerCase() ? 'Currently ' + p.status.toLowerCase() : null,
    p.effects.length ? p.effects.join(', ').toLowerCase() : null]
    .filter(Boolean).join(' \u00b7 ');
  return el('div', { class: 'person ' + cls + (p.isEntered ? ' entered' : ''), style: 'border-left-color:' + OUTCOME_COLOUR[cls] },
    el('span', { class: 'name' },
      p.isEntered ? el('strong', {}, p.urn) : p.urn,
      ' ' + p.name),
    el('span', { class: 'tag', style: 'color:' + OUTCOME_COLOUR[cls] }, tag),
    el('span', { class: 'tag' }, 'Open date: ' + (p.openDate ? formatDate(p.openDate) : 'Not recorded')
      + ' \u00b7 Opening reason: ' + (p.openReason || 'Not recorded')),
    p.closeDate || (p.closeReason && p.closeReason !== 'Not applicable') || p.outcome === 'Closed' || p.status?.toLowerCase() === 'closed'
      ? el('span', { class: 'tag' }, 'Close date: ' + (p.closeDate ? formatDate(p.closeDate) : 'Not recorded')
        + ' \u00b7 Closure reason: ' + (p.closeReason || 'Not recorded')) : null);
}

function linkCaption(link) {
  return el('span', { class: 'link-caption' },
    el('span', {}, link.label),
    el('span', { class: 'link-date' }, 'Link dated ' + (link.linkDate ? formatDate(link.linkDate) : 'not recorded')));
}

function timelineDateLabel(item) {
  if (item.kind === 'association') return 'Link recorded';
  if (!item.date) return null;
  return { opening: 'School opening date', closure: 'School closure date', reviewed: 'Event effective date',
    lifecycle: 'Derived from school lifecycle' }[item.dateSource] || null;
}

function focusedRelationships(item, entered) {
  if (item.pattern !== 'Merge') return null;
  const focus = item.participants.find(p => p.urn === entered.urn);
  if (!focus) return null;
  const byUrn = new Map(item.participants.map(p => [p.urn, p]));
  const directPairs = item.pairs.filter(p => p.fromUrn === entered.urn || p.toUrn === entered.urn);
  const peers = (item.sourceLinks || []).filter(link => {
    const from = byUrn.get(link.fromUrn);
    const to = byUrn.get(link.toUrn);
    return (link.fromUrn === entered.urn || link.toUrn === entered.urn)
      && from?.outcome === 'Continued' && to?.outcome === 'Continued'
      && !item.pairs.some(p => (p.fromUrn === link.fromUrn && p.toUrn === link.toUrn)
        || (p.fromUrn === link.toUrn && p.toUrn === link.fromUrn));
  });
  if (!peers.length || !directPairs.length) return null;
  const relationships = [
    ...directPairs.map(pair => ({ pair, source: null })),
    ...peers.map(source => ({ pair: { kind: 'recorded', fromUrn: source.fromUrn, toUrn: source.toUrn }, source }))
  ];
  return el('div', { class: 'relationship-cards', 'data-event-key': item.key },
    el('p', { class: 'relationship-group-title' }, item.title),
    el('p', { class: 'note' }, 'One merger event \u00b7 ' + relationships.length + ' relationship cards'),
    relationships.map(({ pair, source }) => {
      const from = byUrn.get(pair.fromUrn);
      const to = byUrn.get(pair.toUrn);
      return el('article', { class: 'card relationship-card', 'data-from': pair.fromUrn, 'data-to': pair.toUrn },
        el('div', { class: 'card-head' },
          el('div', { class: 'card-title' },
            el('h2', {}, source ? source.label : from.name + ' merged into ' + to.name),
            el('span', { class: 'relation direct' }, 'Part of the same merger \u00b7 ' + entered.urn + ' ' + entered.name + ' took part')),
          el('span', { class: 'badge', style: 'background:' + COLOUR.Merge }, 'Merge')),
        el('div', { class: 'flow relationship-flow' },
          personBox(from, item),
          el('div', { class: 'arrow relationship-arrow' + (source ? ' recorded' : ''),
            'aria-label': pair.fromUrn + ' to ' + pair.toUrn },
            arrowSvg(), el('span', { class: 'edge-type' }, source ? 'Recorded relationship' : pair.kind === 'transfer' ? 'Provision transfer' : 'Succession'),
            (item.sourceLinks || []).filter(link => (link.fromUrn === pair.fromUrn && link.toUrn === pair.toUrn)
              || (link.fromUrn === pair.toUrn && link.toUrn === pair.fromUrn)).map(linkCaption)),
          personBox(to, item)),
        item.warnings?.length ? el('details', { class: 'dq-warning' },
          el('summary', {}, 'Data quality warnings (' + item.warnings.length + ')'),
          el('ul', {}, item.warnings.map(w => el('li', {}, w)))) : null);
    }));
}
function card(item, entered) {
  const relationships = focusedRelationships(item, entered);
  if (relationships) return relationships;
  if (item.kind === 'association') {
    return el('article', { class: 'card' },
      el('div', { class: 'card-head' },
        el('div', { class: 'card-title' }, el('h2', {}, item.title)),
        el('span', { class: 'badge outline' }, 'Association')),
      el('div', { class: 'association-flow' },
        personBox(item.participants[0], item),
        el('span', { class: 'association-connector' }, 'Associated with'),
        personBox(item.participants[1], item)),
      el('p', { class: 'note' }, 'Recorded link; current activity and membership start or end dates are not confirmed.'));
  }
  const colour = COLOUR[patternOf(item)];
  const relation = item.direct
    ? el('span', { class: 'relation direct' }, 'Direct: ' + entered.urn + ' ' + entered.name + ' took part')
    : el('span', { class: 'relation' }, 'Connected through ' + (item.via ? item.via.urn + ' ' + item.via.name : 'another establishment'));
  const from = item.participants.filter((p) => p.side === 'from');
  const to = item.participants.filter((p) => p.side === 'to');
  const across = (item.sourceLinks || []).filter(link =>
    (from.some(p => p.urn === link.fromUrn) && to.some(p => p.urn === link.toUrn))
    || (to.some(p => p.urn === link.fromUrn) && from.some(p => p.urn === link.toUrn)));

  return el('article', { class: 'card' },
    el('div', { class: 'card-head' },
      el('div', { class: 'card-title' }, el('h2', {}, item.title), relation),
      el('div', { class: 'badges' },
        el('span', { class: 'badge', style: 'background:' + colour }, patternOf(item)),
        item.cause ? el('span', { class: 'badge outline' }, item.cause) : null)),
    el('div', { class: 'flow' + (across.length ? ' dated-flow' : '') },
      el('div', { class: 'side' }, from.map(p => personBox(p, item))),
      el('div', { class: 'arrow' + (across.length ? ' relationship-arrow' : '') }, arrowSvg(), across.map(link =>
        el('span', { class: 'link-observation' },
          across.length > 1 ? el('span', { class: 'link-endpoints' }, link.fromUrn + ' to ' + link.toUrn) : null,
          linkCaption(link)))),
      el('div', { class: 'side' }, to.map(p => personBox(p, item)))),
    item.warnings?.length ? el('details', { class: 'dq-warning' },
      el('summary', {}, 'Data quality warnings (' + item.warnings.length + ')'),
      el('ul', {}, item.warnings.map(w => el('li', {}, w)))) : null,
    item.note && !item.note.startsWith('Discovered from BAU establishment links:')
      ? el('p', { class: 'note' }, item.note) : null);
}

function render() {
  message.hidden = true;
  timeline.hidden = true;
  legend.hidden = true;
  summary.hidden = true;
  promptPanel.hidden = data !== null;
  if (!data) return;

  if (data.error) {
    showMessage('Something went wrong', data.error);
    return;
  }
  if (!data.found) {
    showMessage('Establishment not found', 'No establishment was found for URN ' + data.urn + '. Check the number and try again.');
    return;
  }
  const entered = data.establishment;
  const associations = data.associations || [];
  const direct = data.items.filter((i) => i.direct).length;
  const linked = data.items.length - direct;
  if (data.items.length === 0 && associations.length === 0) {
    showMessage('No reorganisations or associations found', 'No reorganisations or associations are recorded here for URN ' + entered.urn + '.');
    return;
  }
  const counts = [];
  if (data.items.length) counts.push(plural(direct, 'reorganisation'));
  if (associations.length) counts.push(plural(associations.length, 'association'));
  summary.textContent = 'Showing ' + counts.join(' and ') + ' for ' + entered.urn + ' ' + entered.name
    + (linked ? ', and ' + linked + ' connected' : '')
    + (data.truncated ? '. The connected search stopped early because the family is very large.' : '');
  summary.replaceChildren(urnLinks(summary.textContent));
  summary.hidden = false;

  legend.hidden = false;

  const shown = [...data.items, ...associations.map(a => ({
    kind: 'association', key: 'a:' + a.id, title: a.type,
    date: a.linkDate, participants: a.participants, pairs: [], direct: true,
  }))].sort((a, b) => {
    if (!a.date && b.date) return 1;
    if (a.date && !b.date) return -1;
    return (b.date || '').localeCompare(a.date || '') || a.title.localeCompare(b.title);
  });

  const yearOf = (i) => (i.date ? Number(i.date.slice(0, 4)) : 'undated');
  const rows = [];
  let lastYear;
  for (const item of shown) {
    const y = yearOf(item);
    if (y !== lastYear) {
      if (typeof lastYear === 'number' && typeof y === 'number' && lastYear - y > 1) {
        rows.push(el('div', { class: 'row gap' }, el('span'), el('div', { class: 'gap-spine' }, el('span')),
          el('span', { class: 'gap-label' }, 'No entries recorded ' + (y + 1) + (lastYear - y > 2 ? ' to ' + (lastYear - 1) : ''))));
      }
      const yearItems = shown.filter((x) => yearOf(x) === y);
      const associationCount = yearItems.filter(x => x.kind === 'association').length;
      const reorganisationCount = yearItems.length - associationCount;
      const yearCounts = [];
      if (reorganisationCount) yearCounts.push(plural(reorganisationCount, 'reorganisation'));
      if (associationCount) yearCounts.push(plural(associationCount, 'association'));
      rows.push(el('div', { class: 'row year' },
        el('span', { class: 'year-label' }, y === 'undated' ? 'Undated' : String(y)),
        el('div', { class: 'year-spine' }, el('span', { class: 'line' }), el('span', { class: 'dot' }), el('span', { class: 'line' })),
        el('span', { class: 'year-sub' }, yearCounts.join(' and ') + (y === 'undated' ? ' with unknown dates' : ''))));
      lastYear = y;
    }
    const colour = item.kind === 'association' ? '#626a6e' : COLOUR[patternOf(item)];
    rows.push(el('div', { class: 'row' },
      el('span', { class: 'when' }, item.date ? formatDate(item.date) : 'Date unknown',
        timelineDateLabel(item) ? el('small', {}, timelineDateLabel(item)) : null),
      el('div', { class: 'event-spine' }, el('span', { class: 'top' }),
        el('span', { class: 'marker', style: 'background:' + colour + ';box-shadow:0 0 0 2px ' + colour + (item.date ? '' : ';opacity:0.6') }),
        el('span', { class: 'rest' })),
      card(item, entered)));
  }
  rows.push(el('div', { class: 'row end' }, el('span'), el('div', { class: 'end-spine' }, el('span')),
    el('span', { class: 'end-label' }, 'End of timeline')));
  timeline.replaceChildren(...rows);
  timeline.hidden = false;
}

async function load(urn = input.value.trim()) {
  const mine = ++requestNumber;
  clearButton.hidden = input.value.trim() === '';
  const url = new URL(window.location.href);
  if (urn) url.searchParams.set('urn', urn); else url.searchParams.delete('urn');
  window.history.replaceState(null, '', url);
  if (!urn) { data = null; render(); return; }

  try {
    const response = await fetch('/api/timeline?urn=' + encodeURIComponent(urn) + '&connected=' + connectedBox.checked);
    const body = await response.json();
    if (mine !== requestNumber) return;
    data = response.ok ? body : { error: body.error || ('The server returned ' + response.status + '.') };
  } catch (e) {
    if (mine !== requestNumber) return;
    data = { error: 'Could not reach the timeline service. Is it still running?' };
  }
  render();
}

input.addEventListener('input', () => {
  input.value = input.value.replace(/[^0-9]/g, '');
  clearButton.hidden = input.value === '';
});
// Search only through Show; Enter in the text box must not implicitly submit.
input.addEventListener('keydown', (e) => { if (e.key === 'Enter') e.preventDefault(); });
document.getElementById('search').addEventListener('submit', (e) => e.preventDefault());
document.getElementById('show').addEventListener('click', () => load());
clearButton.addEventListener('click', () => { input.value = ''; load(); input.focus(); });
connectedBox.addEventListener('change', () => {
  // Refresh the displayed establishment, without submitting an edited URN.
  if (data?.found) load(String(data.urn));
});

input.value = (new URLSearchParams(window.location.search).get('urn') || '').replace(/[^0-9]/g, '');
// The initial prompt also contains example URNs outside the dynamically built cards.
const promptText = document.createTreeWalker(promptPanel, NodeFilter.SHOW_TEXT);
const promptNodes = [];
while (promptText.nextNode()) promptNodes.push(promptText.currentNode);
for (const node of promptNodes) {
  if (!node.parentElement.closest('a')) node.replaceWith(urnLinks(node.textContent));
}
clearButton.hidden = input.value === '';
render();
