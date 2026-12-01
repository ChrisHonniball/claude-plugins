---
name: "chat-questions"
description: "Use whenever Claude needs to ask Chris one or more questions in chat (a choice between options, a missing detail, a decision before building): shows the questions in an interactive widget with lettered questions, numbered options, notes and one send button, and carries open questions into the next round."
---

# Chat questions

Ask questions in an interactive widget instead of writing them into the reply. Chris picks options, adds notes, and sends every answer back with one button. Questions he hasn't answered yet carry over to the next round with the same letters, so he never has to scroll back.

This is Chris's standard way of being asked questions (his must-follow rules 3 and 4). The plain text 🛑 format is only the fallback where there is no widget.

## 1. Decide what to ask

- Ask only what you can't work out from the conversation, files or memory.
- If Chris asks a question, answer it before asking yours.
- One question per decision. Don't bundle two decisions into one question.
- A question that needs a free answer (a name, a list of ideas) still gets options when there are sensible ones, plus Other. When there truly aren't any, give two options such as "I'll type it out" and "Start without it and I'll react".

## 2. Letters and carry-over

- Questions are labelled with capital letters, never numbers.
- A question keeps its letter until it's answered. Carried-over questions keep their letters; new questions take the next unused letter in the conversation (after Z, start again at A for letters no longer in use).
- Every round shows every still-open question again, in full, marked `carried:true`. Never refer to an open question only by its letter.

## 3. Write each question

The widget's data is a `qs` array. Each question has:
- `l`: the letter
- `q`: the question, phrased as a question
- `ctx` (optional): one short line of context Chris needs to answer (what you found, what it affects)
- `o`: the options, as short plain text, at most 6. Put the reason for an option inside its text after a period ("Private. It only works with your Second Brain").
- `r` (optional): the number of the recommended option, counting from 1
- `m` (optional): `true` when several options can be picked together
- `carried` (optional): `true` for a question carried over from an earlier round

Writing rules:
- No en dashes or em dashes anywhere.
- No tables.
- Options are mutually exclusive unless `m:true`.
- Don't add an "Other" option yourself; the widget always has one.

## 4. Show the widget

**In chat, when the Visualizer (show_widget) is available:** write the rest of your reply first (findings, what you did), then call show_widget with the template below, replacing only the `qs` array. Don't add a line introducing the widget and don't repeat the questions as text: the widget is the only place the questions appear (owner decided). Keep the rest of the template the same so every round looks and reports the same way.

**Where there is no widget tool (for example Claude Code in a terminal):** ask in Chris's text format:

```
🛑 **A. Question?**
1. Option (recommended)
2. Option

---
*N questions above need answers: A, B*
```

Each question starts with 🛑 and a bold letter label; options are a plain numbered list, no italics; no separators inside the message, only one at the very end followed by the italic count line; no "Reply" wording.

### How the template works

Each question is a card with its letter, the question, an optional context line, and its numbered options as buttons. The recommended option has a "Recommended" tag. Below the options are three quieter buttons: Other (opens a note box for a custom answer), Talk it through (Chris wants to discuss before deciding; the note is optional) and Add a note (a note to go with a picked option).

A picked option fills with the accent color, set as an inline `!important` style from JavaScript, because the host page's button styles override class-based colors. Talk it through fills amber. Picking an option clears Other and Talk it through, and the other way round. In a multi-pick question (`m:true`) each option toggles on its own.

When Chris picks an option on a single-pick question, the card folds a moment later into one line showing his answer. Clicking a folded card opens it again. Carried-over questions show a "Still open" tag.

Counters at the bottom, just above the send button, show Answered, Talk it through and Open. They sit at the bottom because that is where Chris finishes and looks before sending (owner decided). "Send answers to Claude" posts the answers into the chat with sendPrompt in a fixed format. Sending with nothing answered shows an error. After sending, the button changes to "Send again" so a changed answer can be resent.

### Widget template

```html
<style>
.qc{border:0.5px solid var(--border);border-radius:12px;padding:12px 14px;margin-bottom:10px;background:var(--surface-2)}
.qh{display:flex;gap:10px;align-items:flex-start;cursor:pointer}
.ql{flex:none;width:26px;height:26px;border-radius:var(--radius);background:var(--bg-accent);color:var(--text-accent);display:flex;align-items:center;justify-content:center;font-weight:500;font-size:14px}
.qt{font-size:15px;line-height:1.5;flex:1}
.qs{display:none;font-size:13px;color:var(--text-secondary);margin-top:2px}
.qc.closed .qs{display:block}
.qc.closed .qb,.qc.closed .qx{display:none}
.qx{font-size:13px;color:var(--text-secondary);margin:4px 0 0 36px}
.qb{margin:10px 0 0 36px}
.op{display:flex;flex-direction:column;gap:6px}
.op button{text-align:left;font-size:14px;padding:6px 10px;display:flex;gap:8px;align-items:center;justify-content:space-between}
.ex{display:flex;gap:6px;flex-wrap:wrap;margin-top:8px}
.ex button{font-size:12px;padding:3px 9px}
.tg{font-size:11px;padding:1px 6px;border-radius:var(--radius);white-space:nowrap}
.tg.rc{background:var(--bg-success);color:var(--text-success)}
.tg.co{background:var(--bg-warning);color:var(--text-warning);margin-left:6px}
.nt{display:block;width:100%;box-sizing:border-box;min-height:32px;margin-top:8px;padding:6px 10px;font-size:13px;line-height:1.5;font-family:inherit;resize:none;overflow:hidden}
.st{background:var(--bg-neutral);border-radius:var(--radius);padding:8px 12px;font-size:13px;color:var(--text-secondary)}
.st b{font-weight:500;font-size:18px;display:block;color:var(--text-primary)}
</style>
<h2 class="sr-only">Questions from Claude: each lettered question has numbered options, Other, Talk it through and a note box, with one button to send every answer back.</h2>
<div style="padding:0.5rem 0">
<div id="list"></div>
<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(110px,1fr));gap:8px;margin-top:12px">
<div class="st"><b id="ca" style="color:var(--text-success)">0</b>Answered</div>
<div class="st"><b id="ct" style="color:var(--text-warning)">0</b>Talk it through</div>
<div class="st"><b id="cn">0</b>Open</div>
</div>
<div style="margin-top:12px;display:flex;gap:10px;flex-wrap:wrap;align-items:center">
<button id="send">Send answers to Claude ↗</button>
<span id="msg" style="font-size:13px"></span>
</div>
</div>
<script>
const qs=[
{l:"A",q:"QUESTION?",ctx:"",o:["OPTION ONE","OPTION TWO"],r:1}
];
const ACC='var(--fill-accent, #185FA5)',TALK='#854F0B';
const st=qs.map(()=>({p:[],mode:null,note:'',showNote:false}));
const list=document.getElementById('list');
const esc=x=>String(x).replace(/[&<>"]/g,m=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[m]));
qs.forEach((q,i)=>{
const c=document.createElement('div');c.className='qc';c.id='q'+i;
const ops=q.o.map((t,j)=>`<button data-i="${i}" data-j="${j+1}" aria-pressed="false"><span>${j+1}. ${esc(t)}</span>${q.r===j+1?'<span class="tg rc">Recommended</span>':''}</button>`).join('');
c.innerHTML=`<div class="qh" data-h="${i}" role="button" tabindex="0" aria-expanded="true"><span class="ql">${esc(q.l)}</span><div style="flex:1"><span class="qt">${esc(q.q)}</span>${q.carried?'<span class="tg co">Still open</span>':''}${q.m?'<span class="tg co" style="background:var(--bg-neutral);color:var(--text-secondary)">Pick any</span>':''}<span class="qs" id="sm${i}"></span></div></div>${q.ctx?`<div class="qx">${esc(q.ctx)}</div>`:''}<div class="qb"><div class="op">${ops}</div><div class="ex"><button data-i="${i}" data-x="other" aria-pressed="false"><i class="ti ti-pencil" aria-hidden="true"></i> Other</button><button data-i="${i}" data-x="talk" aria-pressed="false"><i class="ti ti-message-circle" aria-hidden="true"></i> Talk it through</button><button data-i="${i}" data-x="note"><i class="ti ti-note" aria-hidden="true"></i> Add a note</button></div><textarea class="nt" id="n${i}" rows="1"></textarea></div>`;
list.appendChild(c);
});
function grow(t){t.style.height='auto';if(t.scrollHeight)t.style.height=(t.scrollHeight+2)+'px'}
function paint(b,on,k){b.setAttribute('aria-pressed',on);if(on){b.style.setProperty('background',k,'important');b.style.setProperty('color','#fff','important');b.style.setProperty('border-color',k,'important')}else{['background','color','border-color'].forEach(p=>b.style.removeProperty(p))}}
const done=i=>st[i].p.length>0||(st[i].mode==='other'&&st[i].note.trim()!=='');
function summary(i){const s=st[i],q=qs[i];if(s.mode==='talk')return 'Talk it through'+(s.note.trim()?': '+s.note.trim():'');if(s.mode==='other')return 'Other: '+(s.note.trim()||'(add a note)');if(s.p.length)return s.p.map(n=>n+'. '+q.o[n-1]).join(', ')+(s.note.trim()?' (note: '+s.note.trim()+')':'');return 'Not answered yet'}
function fold(i,c){const e=document.getElementById('q'+i);e.classList.toggle('closed',c);e.querySelector('.qh').setAttribute('aria-expanded',!c);if(!c)e.querySelectorAll('textarea').forEach(grow)}
function upd(){
let a=0,t=0;
qs.forEach((q,i)=>{
const s=st[i],c=document.getElementById('q'+i);
c.querySelectorAll('.op button').forEach(b=>paint(b,s.p.includes(+b.dataset.j),ACC));
paint(c.querySelector('[data-x="other"]'),s.mode==='other',ACC);
paint(c.querySelector('[data-x="talk"]'),s.mode==='talk',TALK);
const n=document.getElementById('n'+i);const show=s.mode||s.showNote;
n.style.display=show?'':'none';
n.placeholder=s.mode==='other'?'Your answer':s.mode==='talk'?'What do you want to talk through? (optional)':'Note (optional)';
if(show)grow(n);
document.getElementById('sm'+i).textContent=summary(i);
if(s.mode==='talk')t++;else if(done(i))a++;
});
document.getElementById('ca').textContent=a;
document.getElementById('ct').textContent=t;
document.getElementById('cn').textContent=qs.length-a-t;
}
list.addEventListener('click',e=>{
const b=e.target.closest('button');
if(b){const i=+b.dataset.i,s=st[i],q=qs[i];document.getElementById('msg').textContent='';
if(b.dataset.j){const j=+b.dataset.j;if(q.m){s.p=s.p.includes(j)?s.p.filter(x=>x!==j):[...s.p,j].sort((x,y)=>x-y)}else{s.p=s.p[0]===j?[]:[j]}if(s.mode==='talk'||(s.mode==='other'&&!q.m))s.mode=null;upd();if(!q.m&&s.p.length&&!s.showNote)setTimeout(()=>fold(i,true),450);return}
const x=b.dataset.x;
if(x==='note'){s.showNote=true;upd();document.getElementById('n'+i).focus();return}
s.mode=s.mode===x?null:x;if(s.mode==='talk'||(s.mode==='other'&&!q.m))s.p=[];upd();if(s.mode)document.getElementById('n'+i).focus();return}
const h=e.target.closest('.qh');if(h){const i=+h.dataset.h;fold(i,!document.getElementById('q'+i).classList.contains('closed'))}
});
list.addEventListener('keydown',e=>{const h=e.target.closest('.qh');if(h&&(e.key==='Enter'||e.key===' ')){e.preventDefault();h.click()}});
list.addEventListener('input',e=>{const m=e.target.id.match(/^n(\d+)$/);if(m){st[+m[1]].note=e.target.value;grow(e.target);upd()}});
document.getElementById('send').onclick=()=>{
const msg=document.getElementById('msg');
if(st.every((s,i)=>!done(i)&&s.mode!=='talk')){msg.style.color='var(--text-danger)';msg.textContent='Answer at least one question first';return}
const bad=qs.findIndex((q,i)=>st[i].mode==='other'&&!st[i].note.trim()&&!st[i].p.length);
if(bad>=0){msg.style.color='var(--text-danger)';msg.textContent='Add your answer for '+qs[bad].l+' (Other) or clear it';fold(bad,false);return}
const out=qs.map((q,i)=>{const s=st[i],n=s.note.trim();
if(s.mode==='talk')return `${q.l}: TALK THROUGH`+(n?': '+n:'');
const parts=[];if(s.p.length)parts.push(q.l+s.p.join(', '));if(s.mode==='other')parts.push((s.p.length?'':q.l+': ')+'Other: '+n);
if(!parts.length)return `${q.l}: OPEN`;
return parts.join(' + ')+(n&&s.mode!=='other'?` (note: ${n})`:'')});
sendPrompt('Here are my answers:\n'+out.join('\n'));
msg.style.color='var(--text-success)';msg.textContent='Sent';document.getElementById('send').textContent='Send again ↗';
};
upd();
</script>
```

The Visualizer forbids comments inside widget code, so keep explanations in this file and out of the template. The `esc` helper keeps characters like `<` in a question or option from breaking the layout.

### In threaded projects

In a threaded Claude project, a thread asks its questions in its own widget, in the thread. The coordinator doesn't copy the questions into the project chat: thread messages reach it as text, so the widget wouldn't come through. Instead, the coordinator forwards a short note that the thread has questions waiting, with the thread's name, the question letters and a link to the thread, for example "Thread 'Scorecard PR' has 2 questions waiting: A, B" plus the link. Chris answers in the thread (owner decided).

## 5. Handle the answers

Answers come back as:

```
Here are my answers:
A2
B1, 3 (note: ...)
C: Other: ...
D: TALK THROUGH: ...
E: OPEN
```

- `A2`: option 2 of question A. `B1, 3`: options 1 and 3 of a pick-any question. A `(note: ...)` goes with the pick and can change what it means, so read it.
- `C: Other: ...`: a custom answer. `A2 + Other: ...` in a pick-any question means both.
- `TALK THROUGH`: Chris wants to discuss before deciding. Reply to each one in plain words first (answer his note, give your view), then ask it again in the next round if it still needs a decision. Don't start work that depends on it.
- `OPEN`: not answered yet. Carry it over.
- If he answers in plain text instead (for example "A2, B1"), treat it the same way.

When every question is answered and none need talking through, say clearly that the questions are done and the work is starting (for example "Ok that's it. I'm going to do the work now."), so Chris can stop watching for messages.

## 6. The next round

When you have more questions, or some came back OPEN or need asking again after talking them through:
- Carry over every open question with its letter and wording, marked `carried:true`. Reword it only if Chris's note showed it was unclear.
- Add new questions with the next unused letters.
- Never drop an open question unless Chris says to.
