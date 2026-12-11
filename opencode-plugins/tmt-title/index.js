// tmt-title — opencode plugin (V2). Verified 2026-10-22 (tmt-cli BUILD-LOG).
// For sessions started by tmt (first user message begins with the tmt turn
// preamble "TMT turn: root="), supply the title from the prompt text after the
// preamble so the hidden `title` agent makes no model call. Other sessions
// (TUI, plain opencode run) are untouched: h.result stays unset and opencode
// generates the title as usual.
function firstUserText(messages) {
  for (const m of messages ?? []) {
    if ((m?.role ?? m?.info?.role) !== 'user') continue;
    const content = m.content ?? m.parts ?? [];
    if (typeof content === 'string') return content;
    for (const p of content) {
      const t = p?.text ?? (p?.type === 'text' ? p?.content : undefined);
      if (typeof t === 'string' && t.trim()) return t;
    }
  }
  return '';
}

export default {
  id: 'tmt-title',
  async setup(ctx) {
    await ctx.session.hook('title', (h) => {
      const text = firstUserText(h.messages);
      if (!text.startsWith('TMT turn: root=')) return; // not a tmt session: default generation
      const body = text.split('\n').slice(1).join(' ').replace(/\s+/g, ' ').trim();
      h.result = `tmt: ${(body || 'turn').slice(0, 70)}`;
    });
  },
};
