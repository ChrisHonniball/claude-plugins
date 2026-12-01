---
name: "test-checklist"
description: "Use when the user says \"let's test this\", \"test this\", \"give me test steps\", or \"let's keep testing\" and similar, for a small change or a full PR in any project: builds or continues a nested pass/fail checklist."
---

# Test checklist

This skill has two modes:
- **New list.** When the user says "let's test this", "time to test", "how do I test this?", "test the PR" or similar, build a fresh checklist (sections 1 to 3).
- **Keep testing.** When the user says "let's keep testing", "keep testing", "back to testing", "continue testing", "retest" or similar, repost the latest list with its progress carried over (section 5).

Don't ask whether they want a checklist. Just build it.

## 1. Work out what is being tested

Use whatever is already in context, in this order:
1. Code, a diff or a PR just written or discussed in this conversation
2. A PR link, diff or files the user shares (read them)
3. The user's description of the change

If nothing in context says what changed, ask one short question ("What did you change?") and stop there.

## 2. Scale the checklist to the change

- **Small or mundane change** (a copy fix, one component, one bug fix): 1 to 3 main steps, 2 to 4 checks each. Always include one check that nothing nearby broke.
- **Feature or full PR**: 4 to 8 main steps, grouped by user flow or area (for example auth, forms, layout, API, build). Put setup first (install, env vars, migrations, dev server), and end with a regression and build step (`npm run build`, lint and type checks when the project has them).

Writing rules:
- Main steps are actions, verb first: "Sign in with a test account".
- Checks start with "Ensure" and describe one thing you can observe: "Ensure a wrong password shows an error message".
- Write checks in plain words that someone can act on without asking what they mean. Name what to do and what to look for, not the implementation idea behind it (not "Ensure input is escaped", but "Ensure a name like <b>Sam</b> shows exactly as typed").
- When how to test a check isn't obvious, add a short `h` hint ("Type <Button> into the name field and save"). Leave `h` out when the check already says how.
- Include the edge cases this change makes likely: empty, invalid and long input, loading and error states, mobile width, signed-out users, a refresh in the middle of a flow.
- Use real routes, component names, commands and field names from the code. Never use generic placeholders.
- Only include checks the user can actually do in their setup. If a check needs something that isn't there yet (a PR, a second account, a deployed site), say so in its `h` hint.
- Keep checks short enough to read at a glance.

## 3. Show the checklist

**In chat, when the Visualizer (show_widget) is available:** write one short sentence saying what the checklist covers, then call show_widget with the template below. Replace only the `steps` array. Keep the rest of the template the same so every checklist looks and reports the same way.

**Where there is no widget tool (for example Claude Code in a terminal):** output the same structure as markdown that the user can fill in and paste back:

```
1. Sign in with a test account
   - [ ] Ensure ...
         How: ...
   - [RETEST] Ensure ... (Fixed: what changed)
   - [LATER] Ensure ... (what's left)
   - [ ] Ensure ... (new)
   Notes:
```

Tell the user to mark each check `[PASS]`, `[FAIL]`, `[SKIP]` or `[LATER]`, add a note after any failure, skip or later, and paste it back.

### The steps data

`steps` holds the main steps. Each one has a title `t`, an optional step note `n`, and a list of checks `c`. A check is either a plain string (untested) or an object. Any check object can carry `h`, a short "How:" hint.

- `{c:"Ensure ...", h:"how to test it"}`: untested, with a hint
- `{c:"Ensure ...", s:"pass"}`: already passed
- `{c:"Ensure ...", s:"fail", n:"the user's note"}`: failed and not fixed yet, with the note kept
- `{c:"Ensure ...", s:"skip", n:"why"}`: skipped because it doesn't apply
- `{c:"Ensure ...", s:"later", n:"what's left"}`: put off until later
- `{c:"Ensure ...", s:"retest", fix:"what changed"}`: failed, then fixed, so it needs testing again
- `{c:"Ensure ...", isNew:true}`: added since the last list

A fresh list uses only plain strings and `h` hints. The status forms are for keep-testing mode (section 5).

### How the template works

Each check has four buttons: Pass, Fail, Skip and Later. The selected button fills with its own color: Pass green, Fail red, Skip gray, Later purple. Clicking the selected button again clears it. The colors are set as inline `!important` styles from JavaScript, because the host page's own button styling overrides class-based colors and would leave a selected button looking gray. If you add another state, give it an entry in `COL`, `PH`, `TAG` and `BTN` and a distinct color.

Marking Fail, Skip or Later shows a note box under the check, outlined in that state's color, with its own prompt ("What went wrong?", "Why skip it?", "What is left to do?"). Notes are kept when the user switches between states, and come prefilled for carried-over items. Every note box, the step notes included, is a text area that grows taller as the user types, so long notes stay readable. A note box also resizes when it first appears and when a folded step is opened. `h` hints show as a muted "How: ..." line under the check.

Checks with `s:"retest"` show an amber "Needs retest" tag and a muted "Fixed: ..." line. Both disappear once the user marks the check, and come back if they clear it. Checks with `isNew` show a blue "New" tag.

Across the top, five counters show Passed, Failed, Retest, Later and Not tested. Skipped checks count as done. Each main step has a badge (done/total, "N to retest", "N for later", "All passed", "Done" when some were skipped, or "N failed"), a notes box (prefilled from `n`), and a title you can click to fold the step away. A step folds itself a moment after the user marks its last check, once every check in it is Pass or Skip. Steps that are already complete when the list is posted start folded. The user can reopen a step by clicking its title, and it won't fold again unless a later change completes it again.

Reset puts the list back to how it was posted, carried-over progress included; it does not wipe it. "Send results to Claude" posts the results back into the chat with sendPrompt in a fixed text format, tagging each check PASS, FAIL, SKIP, LATER, NEEDS RETEST or NOT TESTED.

### Widget template

```html
<style>
.grp{border:0.5px solid var(--border);border-radius:12px;padding:12px 14px;margin-bottom:10px;background:var(--surface-2)}
.hd{display:flex;gap:10px;align-items:center;justify-content:space-between;cursor:pointer;flex-wrap:wrap}
.t{font-size:15px;margin:0}
.badge{font-size:12px;padding:2px 8px;border-radius:var(--radius);background:var(--bg-neutral);color:var(--text-secondary)}
.badge.pass{background:var(--bg-success);color:var(--text-success)}
.badge.fail{background:var(--bg-danger);color:var(--text-danger)}
.badge.part{background:var(--bg-warning);color:var(--text-warning)}
.sub{display:flex;gap:10px;align-items:center;justify-content:space-between;padding:8px 0 8px 12px;border-top:0.5px solid var(--border);flex-wrap:wrap}
.sub .s{font-size:14px;flex:1;min-width:180px}
.tag{font-size:11px;padding:1px 6px;border-radius:var(--radius);margin-left:6px;white-space:nowrap}
.tag.rt{background:var(--bg-warning);color:var(--text-warning)}
.tag.nw{background:var(--bg-accent);color:var(--text-accent)}
.fix,.how{display:block;font-size:12px;color:var(--text-secondary);margin-top:2px}
.seg{display:flex;gap:6px;flex-wrap:wrap}
.seg button{font-size:12px;padding:3px 9px}
.subnote,.note{display:block;width:100%;box-sizing:border-box;min-height:32px;padding:6px 10px;font-size:13px;line-height:1.5;font-family:inherit;resize:none;overflow:hidden;margin-top:6px}
.note{margin-top:10px}
.body{margin-top:8px}
.grp.closed .body{display:none}
.chev{transition:transform .15s;color:var(--text-secondary)}
.grp.closed .chev{transform:rotate(-90deg)}
.stat{background:var(--bg-neutral);border-radius:var(--radius);padding:8px 12px;font-size:13px;color:var(--text-secondary)}
.stat b{font-weight:500;font-size:18px;display:block;color:var(--text-primary)}
</style>
<h2 class="sr-only">Nested testing checklist: main steps contain ensure checks, each marked pass, fail, skip or later, with retest flags, notes and a send button.</h2>
<div style="padding:0.5rem 0">
<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(96px,1fr));gap:8px;margin-bottom:12px">
<div class="stat"><b id="sp" style="color:var(--text-success)">0</b>Passed</div>
<div class="stat"><b id="sf" style="color:var(--text-danger)">0</b>Failed</div>
<div class="stat"><b id="sr" style="color:var(--text-warning)">0</b>Retest</div>
<div class="stat"><b id="sl" style="color:var(--text-pro, #534AB7)">0</b>Later</div>
<div class="stat"><b id="su">0</b>Not tested</div>
</div>
<div id="list"></div>
<div style="margin-top:12px;display:flex;gap:8px;flex-wrap:wrap;align-items:center">
<button id="report">Send results to Claude ↗</button>
<button id="reset"><i class="ti ti-refresh" aria-hidden="true"></i> Reset</button>
<span id="err" style="font-size:13px;color:var(--text-danger)"></span>
</div>
</div>
<script>
const steps=[
{t:"STEP TITLE",n:"",c:["Ensure CHECK ONE",{c:"Ensure CHECK TWO",h:"HOW TO TEST IT"}]}
];
steps.forEach(s=>{s.c=s.c.map(x=>typeof x==='string'?{c:x}:x)});
const V=['pass','fail','skip','later'];
const COL={pass:'var(--fill-success, #3B6D11)',fail:'var(--fill-danger, #A32D2D)',skip:'#5F5E5A',later:'#534AB7'};
const PH={fail:'What went wrong?',skip:'Why skip it? (optional)',later:'What is left to do?'};
const TAG={pass:'PASS',fail:'FAIL',skip:'SKIP',later:'LATER'};
const BTN=[['pass','ti-check','Pass'],['fail','ti-x','Fail'],['skip','ti-player-skip-forward','Skip'],['later','ti-clock','Later']];
const init=()=>steps.map(s=>s.c.map(c=>({v:V.includes(c.s)?c.s:null,rt:c.s==='retest',n:c.s&&c.s!=='pass'&&c.s!=='retest'&&c.n?c.n:''})));
let st=init();
const total=steps.reduce((a,s)=>a+s.c.length,0);
const list=document.getElementById('list');
const esc=x=>String(x).replace(/[&<>"]/g,m=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[m]));
steps.forEach((s,i)=>{
const g=document.createElement('div');g.className='grp';g.id='g'+i;
let subs=s.c.map((c,j)=>`<div class="sub" id="s${i}_${j}"><span class="s">${esc(c.c)}${c.isNew?'<span class="tag nw">New</span>':''}<span class="tag rt" id="rt${i}_${j}">Needs retest</span>${c.h?`<span class="how">How: ${esc(c.h)}</span>`:''}${c.fix?`<span class="fix" id="fx${i}_${j}">Fixed: ${esc(c.fix)}</span>`:''}</span><div class="seg">${BTN.map(([v,ic,l])=>`<button data-i="${i}" data-j="${j}" data-v="${v}" aria-pressed="false"><i class="ti ${ic}" aria-hidden="true"></i> ${l}</button>`).join('')}</div><textarea class="subnote" id="sn${i}_${j}" rows="1"></textarea></div>`).join('');
g.innerHTML=`<div class="hd" data-g="${i}" role="button" aria-expanded="true" tabindex="0"><div style="display:flex;gap:8px;align-items:center"><i class="ti ti-chevron-down chev" aria-hidden="true"></i><span class="t">${i+1}. ${esc(s.t)}</span></div><span class="badge" id="b${i}">0/${s.c.length}</span></div><div class="body">${subs}<textarea class="note" id="n${i}" rows="1" placeholder="Notes for this step (optional)"></textarea></div>`;
list.appendChild(g);
});
function load(){steps.forEach((s,i)=>{const nt=document.getElementById('n'+i);nt.value=s.n||'';grow(nt);s.c.forEach((c,j)=>{document.getElementById(`sn${i}_${j}`).value=st[i][j].n})})}
function grow(t){t.style.height='auto';if(t.scrollHeight)t.style.height=(t.scrollHeight+2)+'px'}
const full=i=>st[i].every(o=>o.v==='pass'||o.v==='skip');
function fold(i,c){const g=document.getElementById('g'+i);g.classList.toggle('closed',c);g.querySelector('.hd').setAttribute('aria-expanded',!c)}
function paint(b,on){const k=COL[b.dataset.v];b.setAttribute('aria-pressed',on);if(on){b.style.setProperty('background',k,'important');b.style.setProperty('color','#fff','important');b.style.setProperty('border-color',k,'important')}else{['background','color','border-color'].forEach(p=>b.style.removeProperty(p))}}
function upd(){
const T={pass:0,fail:0,skip:0,later:0,rt:0};
steps.forEach((s,i)=>{
const G={pass:0,fail:0,skip:0,later:0,rt:0};
s.c.forEach((c,j)=>{
const row=document.getElementById(`s${i}_${j}`);const o=st[i][j];
row.querySelectorAll('.seg button').forEach(b=>paint(b,o.v===b.dataset.v));
const sn=document.getElementById(`sn${i}_${j}`);const show=o.v&&o.v!=='pass';
sn.style.display=show?'':'none';
if(show){sn.placeholder=PH[o.v];sn.style.setProperty('border-color',COL[o.v],'important');grow(sn)}
document.getElementById(`rt${i}_${j}`).style.display=o.rt?'':'none';
const fx=document.getElementById(`fx${i}_${j}`);if(fx)fx.style.display=o.rt?'':'none';
if(o.v)G[o.v]++;if(o.rt)G.rt++;
});
Object.keys(T).forEach(k=>T[k]+=G[k]);
const b=document.getElementById('b'+i);const n=s.c.length;const done=G.pass+G.skip;
b.className='badge'+(G.fail?' fail':done===n?' pass':(done||G.rt||G.later)?' part':'');
b.textContent=G.fail?`${G.fail} failed`:done===n?(G.skip?'Done':'All passed'):G.rt?`${G.rt} to retest`:G.later?`${G.later} for later`:`${done}/${n}`;
});
document.getElementById('sp').textContent=T.pass;
document.getElementById('sf').textContent=T.fail;
document.getElementById('sr').textContent=T.rt;
document.getElementById('sl').textContent=T.later;
document.getElementById('su').textContent=total-T.pass-T.fail-T.skip-T.later-T.rt;
document.getElementById('err').textContent='';
}
list.addEventListener('click',e=>{
const b=e.target.closest('.seg button');
if(b){const i=+b.dataset.i,j=+b.dataset.j,o=st[i][j],was=full(i);o.v=o.v===b.dataset.v?null:b.dataset.v;o.rt=!o.v&&steps[i].c[j].s==='retest';upd();if(!was&&full(i))setTimeout(()=>fold(i,true),400);return}
const h=e.target.closest('.hd');
if(h){const g=document.getElementById('g'+h.dataset.g);g.classList.toggle('closed');h.setAttribute('aria-expanded',!g.classList.contains('closed'));g.querySelectorAll('textarea').forEach(grow)}
});
list.addEventListener('input',e=>{if(e.target.tagName==='TEXTAREA')grow(e.target);const m=e.target.id.match(/^sn(\d+)_(\d+)$/);if(m)st[+m[1]][+m[2]].n=e.target.value});
list.addEventListener('keydown',e=>{const h=e.target.closest('.hd');if(h&&(e.key==='Enter'||e.key===' ')){e.preventDefault();h.click()}});
document.getElementById('reset').onclick=()=>{st=init();load();upd()};
document.getElementById('report').onclick=()=>{
if(st.every(a=>a.every(o=>!o.v))){document.getElementById('err').textContent='Mark at least one check first';return}
const out=steps.map((s,i)=>{
const lines=s.c.map((c,j)=>{const o=st[i][j];const tag=o.v?TAG[o.v]:o.rt?'NEEDS RETEST':'NOT TESTED';const nt=o.v&&o.v!=='pass'?o.n.trim():'';return `   - [${tag}] ${c.c}`+(nt?' — '+nt:'')});
const n=document.getElementById('n'+i).value.trim();
return `${i+1}. ${s.t}\n`+lines.join('\n')+(n?`\n   Notes: ${n}`:'');
});
sendPrompt('Here are my test results:\n'+out.join('\n'));
};
load();upd();steps.forEach((s,i)=>{if(full(i))fold(i,true)});
</script>
```

The Visualizer forbids comments inside widget code, so keep explanations in this file and out of the template. The `esc` helper keeps characters like `<` in a check (for example a component name such as `<Button>`) from breaking the layout.

## 4. Handle the results

When "Here are my test results:" comes back:
- If everything passed or was skipped, confirm in one line and suggest the natural next step (commit, open the PR, merge).
- If anything failed, go through the failures in order. For each one, say the likely cause, pointing to the specific file or code involved, and give the fix. Use the user's notes, since error text and browser details narrow it down. Ask for more detail only when a note is missing and the cause really is unclear.
- If a failure note shows the check itself was unclear or couldn't be done ("what does this mean?", "can't test this here"), that's a problem with the checklist, not the code. Explain the check in plain words and reword it, or add an `h` hint, in the next round.
- If checks came back NOT TESTED or NEEDS RETEST, mention which ones in one line, without nagging.
- If checks came back LATER, list them in one line as a reminder, with the user's notes.
- After fixes, tell the user in one line that they can say "let's keep testing" to get the list back with the fixed items flagged for retest.

## 5. Keep testing

When the user says "let's keep testing" or similar, repost the most recent checklist from this conversation with its progress carried over and any additions. Don't build a new list from scratch.

**Find the current state.**
- Start from the latest checklist you posted (its `steps` array).
- Then read the latest "Here are my test results:" message sent after it. That message is the source of truth for what passed, failed and has notes, because you can't see clicks in the widget that weren't sent.
- If no results were sent after the latest list, carry the list over as it was posted. Say in one line that you didn't get results from the last round, so anything they marked without sending won't show.
- Never invent a status the user didn't send.

**Carry each check over.**
- PASS: `s:"pass"`. Keep it passed.
- FAIL, and fixed since then: `s:"retest"`, with a `fix` line of under ten words saying what changed ("Added null check in useCart"). Drop the user's failure note so the check clearly reads as waiting for a retest. A check counts as fixed when code was changed in this conversation to address it, or when the user says it's fixed. If you're unsure, treat it as not fixed.
- FAIL because the check was unclear or couldn't be done: reword it in plain words or add an `h` hint, and reset it to untested (or `s:"skip"` when it can't be done in this setup at all). Drop the note.
- FAIL, not fixed yet: `s:"fail"`, with the user's note in `n`.
- SKIP: keep `s:"skip"` and its note.
- LATER: keep `s:"later"` and its note.
- NEEDS RETEST: keep `s:"retest"` and its `fix` line.
- NOT TESTED: keep it as a plain string (or an object with its `h` hint).
- Keep each check's `h` hint.
- Step notes: keep them in each step's `n`. If a step note was only about a failure that's now fixed, drop it.

**Add what's new.**
- Add checks for anything that changed since the last list: new code, new behavior, or areas a fix could have affected. Mark each one `isNew:true`.
- Put a new check under the step it belongs to, or add a new step at the end.
- Don't duplicate an existing check.
- If a fix touched something a passed check covers, leave that check passed and add a new regression check for it instead.

**Keep the list stable.**
- Keep existing steps and checks in the same order with the same wording, so results line up from one round to the next. Rewording an unclear check is the one exception.
- Remove an item only when the user asks.
- Before the widget, write one short sentence with the counts, for example "Carried over: 6 passed, 1 still failing, 2 to retest, 1 for later, 3 new." Name any Later items as a reminder. Then call show_widget with the updated `steps` array in the same template.