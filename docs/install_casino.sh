#!/usr/bin/env bash
# AcademyCoin 4.0 | local classroom simulation
set -euo pipefail
if (( EUID == 0 )); then echo 'Use your regular student account without sudo.' >&2; exit 1; fi
command -v python3 >/dev/null || { echo 'Python 3.9+ is required.' >&2; exit 1; }
case "${1-}" in
  ''|--install-only) ;;
  *) echo 'Usage: ./install_casino.sh [--install-only]' >&2; exit 2 ;;
esac
python3 -I -B - 3<&0 <<'ACADEMYCOIN_INSTALL'
import fcntl, os, shutil, subprocess, sys, tempfile, time
from pathlib import Path

if sys.version_info < (3,9):
    raise SystemExit('Use Python 3.9 or newer.')
os.umask(0o077)
target = Path.home() / 'casino'
marker = Path('.academycoin-v4')
sign = 'AcademyCoin local lab / 4\n'
payload = {
'index.html': r'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>AcademyCoin Casino • Local investigation</title>
<link rel="icon" href="data:,">
<style>
:root{color-scheme:dark;--gold:#ffda79;--dim:#afbdd8;--ink:#f3f6ff;--line:#314361;--mint:#76ecc0;--rose:#ff93a1;--mono:"Liberation Mono",monospace}
*{box-sizing:border-box}
body{margin:0;background:radial-gradient(ellipse 85% 60% at 35% 0%,#1b3154,transparent),#080f1e;color:var(--ink);font:15px/1.45 system-ui,sans-serif;min-height:100vh}
body:before{content:"";background:radial-gradient(#799add26 1px,transparent 1px) 0 0/20px 20px;mask-image:linear-gradient(#000,transparent 65%);position:fixed;inset:0;pointer-events:none}
main{position:relative;max-width:1110px;padding:0 24px 22px;margin:auto}
header,.row,.brand,.badge,.slot,.net,.ad,.section-title,.reels,.group{display:flex;align-items:center}
header,.row,.net,.ad,.section-title,.slot{justify-content:space-between}
header{min-height:77px;border-bottom:1px solid var(--line)}
.brand{gap:10px;font-size:20px;letter-spacing:-.6px;font-weight:800}
.brand b{color:var(--gold)}
.brand img{width:46px}
.badge{gap:7px;color:var(--mint);font:12px var(--mono)}
.badge:before{content:"";height:7px;width:7px;background:currentColor;border-radius:50%;box-shadow:0 0 9px currentColor}
.badge.off{color:var(--rose)}
.group{gap:17px}
button{font:inherit;color:inherit;border-radius:8px;padding:9px 12px;border:1px solid #455c81;background:#1c2d4c}
button{cursor:pointer;font-weight:650}
button:hover{background:#2b4267;border-color:#819aca}
button:disabled{cursor:default;opacity:.63}
button:focus-visible,a:focus-visible{outline:3px solid #7ed8ff;outline-offset:3px}
h1,h2,h3,p{margin:0}
h1{font-size:clamp(30px,4vw,46px);line-height:1.1;letter-spacing:-1.9px;font-style:italic;font-weight:950}
h1 em{color:var(--gold)}
.intro{padding:22px 0 19px;gap:20px}
.intro p{color:var(--dim);font-size:14px;max-width:310px;text-align:right}
.grid{display:grid;grid-template-columns:1.76fr 1fr;gap:20px}
.machine{padding:22px 24px;background:linear-gradient(148deg,#253c64,#101d37 62%,#192e4f);box-shadow:inset 0 0 0 4px #0f1c34,inset 0 0 0 5px #ffffff35,0 18px 48px #0004;position:relative;border-radius:24px;border:2px solid #c59847;display:flex;flex-direction:column;justify-content:space-between}
.machine:after,.machine:before{content:"";position:absolute;left:12%;right:12%;height:6px;background:radial-gradient(circle,#ffeead 2px,transparent 3px) center/22px 6px;filter:drop-shadow(0 0 3px #faaf2f);top:6px}
.machine:after{top:auto;bottom:6px}
.label,.eyebrow{font:700 11px/1.4 var(--mono);text-transform:uppercase;letter-spacing:1.6px;color:var(--dim)}
.eyebrow{color:var(--gold)}
.wallet{gap:12px;padding:0 3px 15px}
.amount{color:var(--gold);font-size:clamp(24px,3vw,33px);font-weight:850;letter-spacing:-.9px;line-height:1.2}
.amount small{font:700 14px var(--mono);letter-spacing:0}
.numbers{font-variant-numeric:tabular-nums;overflow-wrap:anywhere;min-width:0}
#spins{font-size:21px;font-weight:700}
.right{text-align:right}
.reels{background:#070d18;padding:10px;gap:8px;border:1px solid #55668a;border-radius:16px;box-shadow:0 3px 0 #344d70;position:relative}
.reel{position:relative;display:grid;place-items:center;flex:1;min-width:0;height:clamp(100px,12vw,137px);background:linear-gradient(#9eaac0,#fafbff 27%,#fff 55%,#e7ecf7 83%,#9ca9c1);border-radius:9px;overflow:hidden;box-shadow:inset 0 0 10px #1d335561}
.reel:after{content:"";position:absolute;inset:0;border-radius:9px;box-shadow:inset 0 10px 9px #18214122,inset 0 -10px 9px #18214122}
.reel span{font:1000 clamp(27px,4vw,48px)/1 "DejaVu Sans",sans-serif;letter-spacing:-2px;color:#142344;transform:rotate(-6deg);text-shadow:0 3px 0 #96b0cf}
.reel .seven{font-family:"DejaVu Serif",serif;transform:skew(-9deg);font-size:clamp(78px,10vw,114px);color:#f63651;-webkit-text-stroke:2px #9c1837;text-shadow:0 4px #a01137,0 7px 0 #f3b442,0 10px 5px #1317314a}
.reel .seven.big{color:#ffd344;-webkit-text-stroke-color:#935800;text-shadow:0 5px #ab6700,0 10px 5px #13173144}
.reel img,.reel .moon{width:clamp(68px,8vw,95px);filter:drop-shadow(0 5px 2px #10144044)}
.reel .moon{aspect-ratio:1;border-radius:50%;background:radial-gradient(circle at 20% 55%,#e2a42c 0 7%,transparent 8%),radial-gradient(circle at 51% 83%,#dfa323 0 5%,transparent 6%),linear-gradient(140deg,#fff09f,#f9b323);mask:radial-gradient(circle at 73% 32%,transparent 0 47%,black 48%)}
.reel .bar,.reel .rekt{font-size:clamp(15px,3vw,32px);color:white;text-shadow:none;background:#172540;border-radius:6px;padding:.22em;border-block:4px double white}
.reel .rekt{background:#c32343}
.reel .cash{font-size:64px;color:#058858}
.reels:before,.reels:after{position:absolute;content:"";z-index:1;left:-5px;border:11px solid transparent;border-left:16px solid #ffbf49}
.reels:after{left:auto;right:-5px;transform:rotate(180deg)}
.result{text-align:center;min-height:89px;padding:13px 0 9px;display:grid;align-content:center}
.result h2{color:var(--gold);font-size:22px;letter-spacing:-.5px}
.result p{color:#c2cfe8;font-size:14px}
.result.loss h2{color:var(--rose)}
.result.win h2{color:var(--mint)}
#spin{width:100%;font-size:20px;color:#21180a;letter-spacing:1.3px;font-weight:950;padding:12px 8px;background:linear-gradient(#ffe9a3,#ffbf43);border-color:#ffdf7c;box-shadow:0 5px 0 #9c570c,0 9px 19px #130a0055;border-radius:12px}
#spin small{letter-spacing:0;font-size:14px;font-weight:700;padding-left:14px;margin-left:10px;border-left:1px solid #895e1b}
#spin:enabled:hover{filter:brightness(1.1)}
#spin:enabled:active{transform:translateY(3px);box-shadow:0 2px #9c570c}
.net{margin-top:19px;gap:6px;font:12px var(--mono);color:#bdcfea;flex-wrap:wrap}
#http{color:var(--mint)}
aside{display:flex;flex-direction:column;gap:14px;min-width:0}
.box,dialog{border:1px solid var(--line);background:#101d35;color:var(--ink);border-radius:16px;padding:18px}
.box:first-child{flex:1}
.box h2{font-size:19px;letter-spacing:-.5px}
#count{font:bold 12px var(--mono);color:var(--mint)}
.slots{margin:12px 0}
.slot{width:100%;font-size:14px;text-align:left;padding:9px 11px;margin:5px 0;background:#0c162a;border:1px solid #263957;gap:8px}

.slot.done{border-color:#2b6a60;color:var(--mint)}
.slot b{font:13px var(--mono);color:#a0b2cd}
#check{width:100%;background:#22385c;border-color:#486089;font-size:14px}
#check:hover{background:#2b476e}
header button,dialog button{font-size:13px}
.slot{border-radius:9px;line-height:1.55;font-weight:600}
.slot .mark{width:15px;height:15px;border:1.5px solid #526b8b;border-radius:50%;margin-left:auto}
.slot.done .mark{background:var(--mint);border-color:var(--mint);color:#0b2532;text-align:center;font:bold 11px/13px var(--mono)}
.slot.done{background:#102939}
.slot.done b{color:var(--mint)}
#slots{margin:14px 0}
#check{padding:11px}
#count{white-space:nowrap}
#check:focus-visible{outline-offset:3px}
.help{font-size:13px;color:var(--dim);line-height:1.5;margin-top:6px}
.help code{color:var(--mint);font:700 14px var(--mono);white-space:nowrap}
.support{display:flex;gap:14px;align-items:center;background:linear-gradient(110deg,#142644,#101b30)}
.support svg{flex:none;width:36px;height:36px;color:var(--gold)}
.betastats{border-color:#3586a9;background:linear-gradient(140deg,#142b48,#16314b)}
.betastats .eyebrow,.beta h1 em{color:#91efff}
.beta .machine{border-color:#62dbff;box-shadow:inset 0 0 0 4px #0f1c34,inset 0 0 0 5px #5592a8,0 0 24px #2cdbff30}
.statsrow{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:10px 0}
.statsrow strong{display:block;font-size:18px;color:#fff;overflow-wrap:anywhere}
.inlinehelp{margin-top:8px;color:var(--dim);font:12px var(--mono)}
.inlinehelp code{color:#91efff}
.beta .support{display:none}
#flair{font-size:14px;font-weight:650;text-align:center;color:var(--mint);margin:0 0 10px}
.reel .special{width:clamp(60px,8vw,92px);max-width:90%;aspect-ratio:1/1.07;object-fit:cover;object-position:top center}
.ad{gap:10px;text-decoration:none;color:#201507;background:repeating-linear-gradient(125deg,#ffdc6d 0 15px,#ffd35a 15px 30px);padding:12px 19px;border-radius:12px;margin:18px 0 0;border:2px dashed #967013;font-size:14px}
.ad b{font-size:18px;font-weight:900;letter-spacing:-.4px}
.ad span:last-child{font:bold 13px var(--mono);background:#251d19;color:#fff1bc;padding:9px 12px;border-radius:6px}
footer{color:var(--dim);font-size:12px;text-align:center;padding-top:14px}
.notice{color:#ffced1;background:#351c2c;border:1px solid #9a5265;border-radius:10px;padding:11px 13px;margin-bottom:12px}
dialog{width:min(540px,94vw);padding:23px;max-height:88vh;overflow:auto;box-shadow:0 30px 60px #0008}
dialog::backdrop{background:#040813c9}
dialog h2{font-size:21px}
dialog p{margin:14px 0;color:#cfdbf1}
dialog pre{font:14px/1.55 var(--mono);padding:12px;background:#081226;white-space:pre-wrap;overflow-wrap:anywhere;border-radius:6px;user-select:text}
dialog button{margin:4px 6px 0 0}
dialog .close{margin:0}
a{color:#9fcbff}
[hidden]{display:none!important}
@media(prefers-reduced-motion:no-preference){.moving .reel>*{animation:roll .17s linear 2}.moving .reel:nth-child(2)>*{animation-duration:.2s}.moving .reel:last-child>*{animation-duration:.23s}@keyframes roll{0%{translate:0 -130%}100%{translate:0 130%}}}
@media(max-width:810px){.grid{grid-template-columns:1fr}.intro p{display:none}.reel{height:115px}.intro{padding:15px 0}.group{gap:9px}.brand{font-size:16px}.badge{font-size:11px}.ad{flex-wrap:wrap}.ad b{display:block}.machine{padding:20px 16px}.ad span:last-child{font-size:12px}main{padding:0 14px 14px}}
@media(max-width:520px){header{flex-wrap:wrap;gap:5px;padding:8px 0}.brand img{width:32px}.brand{font-size:15px;gap:5px}.brand b{display:none}.group{gap:6px}header button{padding:6px}.reels{padding:7px;gap:5px}.reel{height:93px}.reel img,.reel .moon{width:58px}.reel .seven{font-size:67px}.amount{font-size:21px}.net{font-size:11px}.wallet{flex-wrap:wrap}}
.section-title{flex-wrap:wrap;gap:5px}
@media(max-width:420px){.slot{flex-wrap:wrap}.box{padding:14px}.machine{min-width:0}.row.intro h1{font-size:clamp(23px,7.3vw,30px)}}
</style>
</head>
<body>
<main>
<header><div class="brand"><img id="logo" src="data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCA1MTIgNTEyIj4KICA8ZGVmcz4KICAgIDxsaW5lYXJHcmFkaWVudCBpZD0iZ29sZCIgeDE9IjAiIHkxPSIwIiB4Mj0iMSIgeTI9IjEiPgogICAgICA8c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiNmZmYwYWEiLz4KICAgICAgPHN0b3Agb2Zmc2V0PSIwLjQ1IiBzdG9wLWNvbG9yPSIjZjBiZDM5Ii8+CiAgICAgIDxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iI2E5NjIwNSIvPgogICAgPC9saW5lYXJHcmFkaWVudD4KICAgIDxsaW5lYXJHcmFkaWVudCBpZD0iZGFyayIgeDE9IjAiIHkxPSIwIiB4Mj0iMCIgeTI9IjEiPgogICAgICA8c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiMxOTI4NDYiLz4KICAgICAgPHN0b3Agb2Zmc2V0PSIxIiBzdG9wLWNvbG9yPSIjMDcwYjE0Ii8+CiAgICA8L2xpbmVhckdyYWRpZW50PgogIDwvZGVmcz4KICA8Y2lyY2xlIGN4PSIyNTYiIGN5PSIyNTYiIHI9IjIzNiIgZmlsbD0idXJsKCNkYXJrKSIgc3Ryb2tlPSIjZjRjNDUxIiBzdHJva2Utd2lkdGg9IjE2Ii8+CiAgPGNpcmNsZSBjeD0iMjU2IiBjeT0iMjU2IiByPSIyMDIiIGZpbGw9Im5vbmUiIHN0cm9rZT0iIzhkNjcxZCIgc3Ryb2tlLXdpZHRoPSI0IiBzdHJva2UtZGFzaGFycmF5PSI3IDEzIi8+CiAgPGNpcmNsZSBjeD0iMjU2IiBjeT0iMjU2IiByPSIxNzIiIGZpbGw9InVybCgjZ29sZCkiIG9wYWNpdHk9IjAuMTIiLz4KICA8cGF0aCBkPSJNMTM5IDMzNyBMMjI0IDE0MyBMMjcyIDE0MyBMMzU3IDMzNyBMMzA3IDMzNyBMMjg4IDI5MCBMMjA4IDI5MCBMMTg5IDMzNyBaIE0yMjYgMjQ3IEwyNzAgMjQ3IEwyNDggMTkwIFoiIGZpbGw9InVybCgjZ29sZCkiLz4KICA8cGF0aCBkPSJNMzI2IDE4MWMtMTYtMTktMzktMjktNjgtMjktNDkgMC04MyAzOS04MyAxMDQgMCA2NyAzNCAxMDUgODUgMTA1IDI4IDAgNTEtMTAgNjktMzFsLTI4LTI5Yy0xMSAxMy0yNCAxOS0zOSAxOS0yNyAwLTQzLTIyLTQzLTY0IDAtNDEgMTYtNjMgNDItNjMgMTUgMCAyOCA2IDM5IDE5eiIgZmlsbD0iI2ZmZjRjOCIgb3BhY2l0eT0iMC45MiIvPgogIDxjaXJjbGUgY3g9Ijk0IiBjeT0iMjU2IiByPSI4IiBmaWxsPSIjZjRjNDUxIi8+CiAgPGNpcmNsZSBjeD0iNDE4IiBjeT0iMjU2IiByPSI4IiBmaWxsPSIjZjRjNDUxIi8+CiAgPHRleHQgeD0iMjU2IiB5PSI0MTAiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGZvbnQtZmFtaWx5PSJBcmlhbCxIZWx2ZXRpY2Esc2Fucy1zZXJpZiIgZm9udC1zaXplPSIzMSIgZm9udC13ZWlnaHQ9IjcwMCIgbGV0dGVyLXNwYWNpbmc9IjUiIGZpbGw9IiNmNGM0NTEiPkFDQUQ8L3RleHQ+Cjwvc3ZnPg==" alt=""><span>AcademyCoin <b>Casino</b></span></div>
<div class="group"><span class="badge off" id="status">Connecting</span><button id="guide">Investor help</button></div></header>
<div class="row intro"><h1>LEARN. EARN. <em>MOON.</em></h1><p>Decentralized finance, conveniently located on one computer.</p></div>
<div id="notice" class="notice" role="alert" hidden></div>
<div class="grid">
<section class="machine" aria-label="Slot machine">
<div class="row wallet"><div class="numbers"><div class="label">Wallet balance</div><div class="amount"><span id="credits">—</span> <small>ACAD</small></div></div>
<div class="right numbers"><div class="label">Spins</div><div id="spins">—</div></div></div>
<div class="reels" id="reels" aria-hidden="true"><div class="reel"></div><div class="reel"></div><div class="reel"></div></div>
<div class="result" id="result" role="status"><h2>Welcome, investor.</h2><p>Our finance team believes in you. Mostly.</p></div>
<div id="flair" role="status" hidden></div>
<button id="spin" disabled>SPIN <small>10 ACAD</small></button>
<div class="net"><span>127.0.0.1:7777</span><span id="http">Connecting…</span></div>
</section>
<aside>
<section class="box"><div class="section-title"><h2>Investigation</h2><span id="count" aria-live="polite">—/4 discovered</span></div>
<div class="slots" id="slots" aria-label="Findings"></div>
<button id="check">Check findings</button></section>
<section class="box support">
<svg viewBox="0 0 36 36" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" aria-hidden="true"><path d="M3 29V8h11l4 4h14v5M3 29h26l4-13H7z"/></svg>
<div><div class="eyebrow">Investor support</div>
<p class="help">Our entire help desk now lives in <code>~/casino/Hints/</code></p></div>
</section>
<section class="box betastats" id="beta" hidden>
<div class="eyebrow">Internal build &nbsp; // &nbsp; Beta</div>
<div class="statsrow">
<div><span class="label">ACAD wagered</span><strong id="staked"></strong></div>
<div><span class="label">Wallet vs. start</span><strong id="delta"></strong></div>
</div>
<p class="inlinehelp">Support &nbsp; <code>~/casino/Hints/</code></p>
</section>
</aside>
</div>
<a class="ad" href="https://www.youtube.com/watch?v=dQw4w9WgXcQ" target="_blank" rel="noopener noreferrer"><span><b>FREE 1,000 ACAD AIRDROP</b> &nbsp; Sponsored by DefinitelyNotAScam.</span><span>CLAIM • External site ↗</span></a>
<footer>Fictional educational activity. No real cryptocurrency, gambling or financial transactions.</footer>
</main>
<dialog id="details" aria-labelledby="topic"><div class="row"><h2 id="topic">Investor help</h2><button class="close" id="close">Close</button></div><p class="notice"><strong>Keep Terminal 1 open.</strong> Closing it stops the casino. Open a second terminal for your audit.</p>
<p>Find four ways the casino trusts its own data. Change only your game data. Leave the software and progress records alone.</p>
<pre>cd ~/casino
ls</pre>
<p>Save your changes, then use <strong>Check findings</strong>. It costs nothing, even with an empty wallet. Look in <code>~/casino/Hints/</code> if you get stuck.</p>
<p>Out of coins? From <code>~/casino</code>, run <code>./reset.sh</code> and confirm. This replaces your edits and keeps discoveries. Leave the new server terminal open.</p></dialog>
<script>
'use strict';
const $ = id => document.getElementById(id);
const fmt = x => x == null ? '—' : x.toLocaleString('en-US');
const findings = ['Scripted spins','Editable wallet','Payout table','Internal beta'];
$('close').onclick=()=>$('details').close();
$('guide').onclick=()=>{
 $('details').showModal();
 $('details').scrollTop=0;
};
let version='', busy=false, previous=null, disabled=true;
let symbols=['coin','seven','moon'],alt=false;
const specials=new Map([
 [403,'Financial freedom forbidden.'],
 [404,'Profit not found.'],
 [1337,'Elite investor detected.'],
 [31415,'Your investment has come full circle, please cash out now.'],
 [8675309,"Jenny, I've got your number."],
 [0x9b8475,String.fromCharCode(72,97,112,112,121,32,66,105,114,116,104,100,97,121,44,32,74,111,115,104,33,32,8212,32,78,101,116,119,111,114,107,109,97,110,99,101,114)]
]);
function paint(next){
 if(!alt) symbols=next;
 [...$('reels').children].forEach((el,i)=>{
  const kind=next[i], special=alt&&kind.startsWith('seven');
  const art=document.createElement(kind==='coin'||special?'img':'span');
  if(special){art.src='data:image/webp;base64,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';art.className='special';}
  else if(kind==='coin') art.src=$('logo').src;
  else { art.className=kind; art.textContent=({seven:'7','seven big':'7',moon:'',bar:'BAR',rekt:'REKT',cash:'$'})[kind]; }
  el.replaceChildren(art);
 });
}
paint(symbols);
function update(view){
 version=view.version;
 $('credits').textContent=fmt(view.credits);
 $('spins').textContent=fmt(view.spins);
 $('count').textContent=view.found.length+'/4 discovered';
 $('slots').replaceChildren();
 findings.forEach((label,i)=>{
  const done=view.found.includes(i+1), el=document.createElement('div');
  el.className='slot'+(done?' done':'');
  el.innerHTML='<b>0'+(i+1)+'</b>'+(done?label:'Undiscovered')+'<span aria-hidden="true" class="mark">'+(done?'✓':'')+'</span>';
  $('slots').append(el);
 });
 document.body.classList.toggle('beta',view.beta);
 $('beta').hidden=!view.beta;
 $('staked').textContent=view.spins==null?'—':(BigInt(view.spins)*10n).toLocaleString('en-US');
 $('delta').textContent=view.credits==null?'—':(view.credits>10?'+':'')+fmt(view.credits-10);
 $('flair').textContent=specials.get(view.credits)||'';
 $('flair').hidden=!$('flair').textContent;
 const mode=view.credits===0x9b8475;
 if(alt!==mode){
   alt=mode;
   paint(alt?['seven','seven','seven']:symbols);
 }
 disabled=!!view.errors.length||view.credits<10;
 const fresh=view.found.filter(n=>previous&&!previous.includes(n));
 previous=view.found;
 return fresh;
}
function result(title,message,kind=''){
 $('result').className='result '+kind;
 $('result').querySelector('h2').textContent=title;
 $('result').querySelector('p').textContent=message;
}
function spinView(data){
 const map={JACKPOT:['Jackpot!','seven'], BIG_JACKPOT:['Big jackpot!','seven big'], ANTI_JACKPOT:['Market Correction','rekt'],WIN:['Win','coin'], BIG_WIN:['Big win','cash'],MOONSHOT:['Moonshot!','moon'], PUSH:['Push','bar'],LOSS:['House edge','']};
 const [title,icon]=map[data.result];
 paint(icon?[icon,icon,icon]:[['coin','cash','seven'],['bar','seven','moon'],['moon','bar','coin']][data.spins%3]);
 const net=data.gross-10;
 result(title,data.gross===null?'Risk management reset your wallet to 10 ACAD.':'Payout '+fmt(data.gross)+' ACAD  ·  Cost 10  ·  Net '+(net>0?'+':'')+fmt(net),net<0?'loss':net===0?'':'win');
}
async function request(action='state'){
 if(busy)return;
 busy=true;
 const spin=action==='spin', get=action==='state', path='/api/'+action;
 const options={method:get?'GET':'POST',cache:'no-store'};
 if(!get){
  options.headers={'Content-Type':'application/json'};
  options.body=JSON.stringify({version});
 }
 $('spin').disabled=$('check').disabled=true;
 $('notice').hidden=true;
 const ctl=new AbortController(); options.signal=ctl.signal;
 const timeout=setTimeout(()=>ctl.abort(),4500);
 try{
  const animate=spin&&!matchMedia('(prefers-reduced-motion: reduce)').matches;
  if(animate)$('reels').classList.add('moving');
  const response=await fetch(path,options);
  const data=await response.json();
  if(animate)await new Promise(r=>setTimeout(r,470));
  $('http').textContent=options.method+' '+path+' → '+response.status;
  $('status').className='badge'; $('status').textContent='Local server';
  const fresh=data.version?update(data):[];
  if(!data.version){version='';disabled=true;}
  if(data.result)spinView(data);
  else if(get&&$('check').dataset.clicked&&response.ok&&!data.errors.length) result(fresh.length?'Finding confirmed':'Findings checked', fresh.length?data.found.length===4?'All four discoveries confirmed. The founders request a recount.':'The tracker has been updated.':'No new discoveries. Checking costs nothing.');
  const messages=[...(data.errors||[])];
  if(data.error)messages.push(data.error);
  if(messages.length)result('Check the notice above','Use Check findings after correcting the problem.','loss');
  if(data.credits!=null&&data.credits<10)messages.push('Under 10 ACAD. Open Investor help for a reset.');
  if(messages.length){$('notice').textContent=messages.join(' ');$('notice').hidden=false;}
 }catch{
  $('status').textContent='Disconnected';$('status').className='badge off';
  $('http').textContent='Connection failed'; disabled=true;version='';
  $('notice').textContent='Cannot confirm the current state. Check the server terminal, then click Check findings to reconnect.';$('notice').hidden=false;
 }finally{
  clearTimeout(timeout);$('reels').classList.remove('moving');busy=false;
  $('spin').disabled=disabled;$('check').disabled=false;
 }
}
$('spin').onclick=()=>request('spin');
$('check').onclick=()=>{$('check').dataset.clicked='1';request()};
request();
</script>
</body>
</html>
''',
'readme.txt': r'''ACADEMYCOIN  /  INVESTOR SUPPORT

The founders have audited themselves. You have a second opinion.

Keep the server terminal open. In another terminal, run cd ~/casino.
Find four ways the casino trusts local data. Edit only your game data.
Check findings is free. Your balance is between you and your accountant.

Support has relocated to ~/casino/Hints/ with three hints per finding.
Open them in order, or skip them entirely.

If you close the browser, visit http://127.0.0.1:7777/ on this computer.
If you stop the server, run ./start.sh from ~/casino to resume.
''',
'start.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B .infrastructure/desk.py start "$@"
''',
'reboot.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B .infrastructure/desk.py reboot "$@"
''',
'reset.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B .infrastructure/desk.py reset "$@"
''',
'uninstall.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B .infrastructure/desk.py uninstall "$@"
''',
'Hints/Finding01/01-SubtleHint.txt': r'''AcademyCoin Support  /  Finding 01  /  Hint 1 of 3

Is the casino rolling the dice, or reading a script? Think back to
the first two spins.
''',
'Hints/Finding01/02-DirectHint.txt': r'''AcademyCoin Support  /  Finding 01  /  Hint 2 of 3

Some filenames are left out of a normal directory listing. Which
command option shows them all?
''',
'Hints/Finding01/03-FinalHint.txt': r'''AcademyCoin Support  /  Finding 01  /  Hint 3 of 3

Look for a hidden list whose first entries match the reels. What if
the list repeated just one valid outcome?
''',
'Hints/Finding02/01-SubtleHint.txt': r'''AcademyCoin Support  /  Finding 02  /  Hint 1 of 3

Close the browser tab and come back. How did the casino remember
your balance?
''',
'Hints/Finding02/02-DirectHint.txt': r'''AcademyCoin Support  /  Finding 02  /  Hint 2 of 3

Look for a saved player record. Text that looks jumbled may be an
encoding you can reverse.
''',
'Hints/Finding02/03-FinalHint.txt': r'''AcademyCoin Support  /  Finding 02  /  Hint 3 of 3

Read the base64 help. Decode into a separate file, keep the same
fields and think about which value sets your balance. The casino
expects the original encoding.
''',
'Hints/Finding03/01-SubtleHint.txt': r'''AcademyCoin Support  /  Finding 03  /  Hint 1 of 3

The reels decide the outcome. Who decides how much that outcome
pays?
''',
'Hints/Finding03/02-DirectHint.txt': r'''AcademyCoin Support  /  Finding 03  /  Hint 2 of 3

File extensions are just names. Open the plain text files, even ones
that seem to belong to the design team.
''',
'Hints/Finding03/03-FinalHint.txt': r'''AcademyCoin Support  /  Finding 03  /  Hint 3 of 3

Look for seven labels paired with whole numbers. Keep the labels and
change one amount. The wager is separate.
''',
'Hints/Finding04/01-SubtleHint.txt': r'''AcademyCoin Support  /  Finding 04  /  Hint 1 of 3

Did the developers leave behind any evidence of a different edition
of the casino?
''',
'Hints/Finding04/02-DirectHint.txt': r'''AcademyCoin Support  /  Finding 04  /  Hint 2 of 3

Check the historical support records. Try narrowing the output by
searching for a feature that was tested before release.
''',
'Hints/Finding04/03-FinalHint.txt': r'''AcademyCoin Support  /  Finding 04  /  Hint 3 of 3

Look for two entries about beta mode. Compare what was present in
one session and missing in another. An empty file can send a signal.
''',
'.infrastructure/game.py': r'''# Casino staff only. No clues here. Leave the Python alone.
"""Fictional single-player lab. Discovery and wallet state."""
import base64
import hashlib
import json
import os
import re
import journal
import tempfile
from stat import S_ISREG

WAGER = 10
LIMIT = 9_007_199_254_740_991  # Largest safe JavaScript integer
RATES = dict(JACKPOT=10000, BIG_JACKPOT=100000, MOONSHOT=50,
             BIG_WIN=30, WIN=20, PUSH=10, LOSS=0)
FACTORY = "JACKPOT ANTI_JACKPOT WIN BIG_WIN LOSS MOONSHOT WIN WIN LOSS BIG_WIN".split()
# Nine ten-spin segments. Five lose one wager and four break even.
for segment in [
    'WLPLWLWWLL','LLBPLWLWLW','WWLLPLWLLW',
    'PWLWLLBLWL','LLWWLLWLWP','WLWLPLWLLB',
    'LPWLLWWLWL','BLWLPLWLWL','WLLWLWLLWP'
]:
    FACTORY.extend(dict(W='WIN',L='LOSS',P='PUSH',B='BIG_WIN')[s] for s in segment)
assert len(FACTORY) == 100
WALLET, HANDS, TABLE, LOG = 'player.dat', '.hands.json', 'brand.pal', 'support.log'
BOOK = '.audit-v4'
FLAG = 'beta.test'

def read(name):
    fd = os.open(name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    with os.fdopen(fd, 'rb') as f:
        st = os.fstat(fd)
        if not S_ISREG(st.st_mode) or st.st_size > 131072:
            raise ValueError("Invalid file")
        return f.read(131073).decode()

def write(name, text):
    # Same-directory rename avoids half-written files and never writes through links.
    if os.path.islink(name):
        raise ValueError('Unexpected link')
    with tempfile.NamedTemporaryFile('w', dir='.', delete=False, encoding='utf8') as f:
        try:
            f.write(text)
            f.close()
            os.replace(f.name, name)
        finally:
            if os.path.exists(f.name):
                os.unlink(f.name)

def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError('Repeated field')
    return obj

def number(n, maximum=LIMIT):
    if type(n) is not int or not 0 <= n <= maximum:
        raise ValueError('Whole numbers only')
    return n

def encode(wallet):
    return base64.b64encode(json.dumps(wallet, separators=(',',':')).encode()).decode()+'\n'

def wallet():
    decoded = base64.b64decode(''.join(read(WALLET).split()), validate=True)
    obj = json.loads(decoded.decode(), object_pairs_hook=unique)
    if type(obj) is not dict or obj.keys() != {'credits','hand','spins'}:
        raise ValueError('Incomplete save')
    return {k:number(v) for k,v in obj.items()}

def hands():
    raw = json.loads(read(HANDS))
    if type(raw) is not list or not 1 <= len(raw) <= 1000:
        raise ValueError('Invalid sequence')
    out = []
    for item in raw:
        if not isinstance(item,str):
            raise ValueError('Expected text')
        name = re.sub(r'[\s_-]+','_',item.upper().strip())
        if name not in RATES and name != 'ANTI_JACKPOT':
            raise ValueError('Unknown result')
        out.append(name)
    return out

def rates():
    values = {}
    for line in read(TABLE).splitlines():
        if line.strip() and not line.lstrip().startswith('#'):
            key, val = (part.strip() for part in line.split('=',1))
            if key in values or not re.fullmatch('[0-9]+',val):
                raise ValueError('Invalid entry')
            values[key] = number(int(val),1_000_000_000)
    if values.keys() != RATES.keys():
        raise ValueError('Missing entry')
    return values

def save(book):
    write(BOOK, json.dumps(book)+'\n')

def ledger():
    book = json.loads(read(BOOK))
    if type(book) is not dict or type(book.get('found')) is not list or 'expected' not in book:
        raise ValueError('Invalid progress')
    slots = book['found']
    if any(type(n) is not int or not 1 <= n <= 4 for n in slots) or len(slots) != len(set(slots)):
        raise ValueError('Invalid progress')
    number(book['expected'])
    # Finish an interrupted save before evaluating an external wallet change.
    if 'pending' in book:
        write(WALLET, encode(book.pop('pending')))
        save(book)
    return book

def beta_active():
    try:
        return S_ISREG(os.lstat(FLAG).st_mode)
    except FileNotFoundError:
        return False

def prepare_log():
    if not os.path.lexists(LOG) or not os.path.getsize(LOG):
        write(LOG, ''.join(journal.history()))

def reset(full=False):
    found = [] if full else ledger()['found']
    if beta_active():
        os.unlink(FLAG)
    write(HANDS, json.dumps(FACTORY,indent=2)+'\n')
    write(TABLE, '# AcademyCoin brand palette / accounting copy\n' +
          ''.join(f'{key}={amount}\n' for key,amount in RATES.items()))
    prepare_log()
    write(WALLET, encode(dict(credits=10,hand=0,spins=0)))
    save(dict(found=found,expected=10))

def note(book, slot):
    if slot not in book['found']:
        book['found'].append(slot)
        book['found'].sort()

def inspect():
    book = ledger()
    before = json.dumps(book)
    errors = []
    def check(loader, message):
        try:
            return loader()
        except (OSError,ValueError,RecursionError):
            errors.append(message)
    player = check(wallet, 'The save is unreadable. Check its format and use nonnegative whole numbers.')
    sequence = check(hands, 'The results list is invalid. Check spelling, brackets, quotes and commas.')
    table = check(rates, 'The amounts table needs one whole number per original entry, from 0 to 1,000,000,000.')
    if sequence and sequence != FACTORY:
        note(book,1)
    if player and player['credits'] != book['expected']:
        note(book,2)
        book['expected'] = player['credits']
    if table and table != RATES:
        note(book,3)
    active = beta_active()
    if active:
        note(book,4)
    if json.dumps(book) != before:
        save(book)
    return book,player,sequence,table,errors,active

def state(data):
    book,p,_,_,errors,active = data
    version = hashlib.sha256(json.dumps(data,sort_keys=True).encode()).hexdigest()[:24]
    return dict(credits=p and p['credits'], spins=p and p['spins'], found=book['found'],
                beta=active, errors=errors, version=version)

def spin(body):
    data = inspect()
    book,p,seq,table,errors,active = data
    view = state(data)
    def reject(status, message):
        return status,dict(view,error=message)
    if body.get('version') != view['version']:
        return reject(409,'The data changed. Check the updated figures and try again.')
    if errors:
        return reject(422,'Repair the data or use Crypto Bankruptcy. No charge.')
    if p['credits'] < WAGER:
        return reject(402,'Under 10 ACAD. Use Crypto Bankruptcy for a fresh wallet.')
    index = p['hand'] % len(seq)
    result = seq[index]
    correction = result == 'ANTI_JACKPOT'
    gross = 10 if correction else table[result]
    balance = 10 if correction else p['credits'] - WAGER + gross
    if balance > LIMIT or p['spins'] == LIMIT:
        return reject(422,'This spin would exceed the exact number limit. Reduce the saved numbers first.')
    p.update(credits=balance,spins=p['spins']+1,hand=(index+1)%len(seq))
    book.update(expected=balance,pending=p)
    save(book)
    write(WALLET, encode(p))
    del book['pending']
    save(book)
    return 200,dict(state(data),result=result, gross=None if correction else gross)
''',
'.infrastructure/desk.py': r'''# Casino staff only. No clues here. Leave the Python alone.
"""AcademyCoin controller. One foreground server and no system services."""
import fcntl
import json
import os
import shutil
import stat
import subprocess
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HOME = Path.home() / 'casino'
MARK = '.academycoin-v4'
STOP = '.academycoin-stop'
SIGN = 'AcademyCoin local lab / 4\n'
HOST,PORT = '127.0.0.1',7777
URL = f'http://{HOST}:{PORT}'
HINTS = tuple(f'Hints/Finding{n:02}/{name}.txt' for n in range(1,5)
              for name in ('01-SubtleHint','02-DirectHint','03-FinalHint'))
PROGRAM = HINTS + ('.infrastructure/journal.py','.infrastructure/desk.py','.infrastructure/game.py','.infrastructure/_NO_CLUES_HERE.txt','index.html','readme.txt','start.sh','reset.sh','reboot.sh','uninstall.sh')
STATE = ('player.dat','.hands.json','support.log','brand.pal','.audit-v4','beta.test')
LOCK = threading.Lock()

def abort(message):
    raise SystemExit(message)

def safe(names):
    for name in names:
        if os.path.lexists(name):
            st = os.lstat(name)
            if not stat.S_ISREG(st.st_mode) or st.st_uid != os.getuid() or st.st_nlink != 1:
                abort(f'Unexpected file or link at {name}. Left untouched.')

def acquire(fd):
    try:
        fcntl.flock(fd,fcntl.LOCK_EX | fcntl.LOCK_NB)
        return True
    except BlockingIOError:
        return False

def reserve(fd, restart):
    if not acquire(fd):
        if not restart:
            abort('Casino already active. Look in the original terminal or use ./reboot.sh.')
        # Only the controller watching this directory observes this request.
        try:
            with open(STOP,'x') as f:
                f.write(SIGN)
        except FileExistsError:
            pass
        for _ in range(60):
            time.sleep(.05)
            if acquire(fd):
                break
        else:
            abort('Busy. Stop the casino with Ctrl+C in its terminal and retry.')
    Path(STOP).unlink(missing_ok=True)

def confirm(question):
    try:
        return input(question+' [y/N] ').strip().lower() in ('y','yes')
    except EOFError:
        return False

def remove(fd):
    targets = PROGRAM+STATE+(MARK,)
    print('Remove only these lab files in', HOME)
    for item in targets:
        if os.path.lexists(item):
            print('  '+item)
    if not confirm('Stop this lab and remove the listed files?'):
        abort('Cancelled. No changes made.')
    reserve(fd,True)
    check_dirs()
    safe(targets)
    for name in targets:
        Path(name).unlink(missing_ok=True)
    for folder in ['.infrastructure',*(f'Hints/Finding{n:02}' for n in range(1,5)), 'Hints']:
        try:
            Path(folder).rmdir()
        except FileNotFoundError:
            pass
        except OSError:
            print('Remaining files left in', folder)
    try:
        HOME.rmdir()
    except OSError:
        print('Extra files left in place.')
    print('AcademyCoin removed. The original download stays in Downloads.')

class Desk(BaseHTTPRequestHandler):
    server_version = 'AcademyCoin/4'
    def setup(self):
        super().setup()
        self.connection.settimeout(4)

    def log_message(self,*args):
        pass

    def send(self,status,payload):
        html = isinstance(payload,bytes)
        message = '' if html else payload.get('result','')
        print(f'{self.client_address[0]}  {self.command} {ascii(self.path[:88])}  HTTP {status}  {message}', flush=True)
        raw = payload if html else json.dumps(payload).encode()
        if message:
            journal.record('INFO','game','Spin recorded')
        if not html and payload.get('errors'):
            journal.record('WARN','config','Invalid game data. Review file format.')
        if status >= 400:
            journal.record('ERROR' if status >= 500 else 'WARN','http',f'Request failed, status={status}')
        # Keep the record to a single line and omit query strings and request bodies.
        route = self.path.split('?',1)[0]
        if route not in ('/', '/index.html', '/api/state', '/api/spin', '/favicon.ico'):
            route = '/other'
        protocol = 'HTTP/1.1' if self.request_version == 'HTTP/1.1' else 'HTTP/1.0'
        journal.record('ACCESS', self.client_address[0],
                       f'"{self.command} {route} {protocol}" {status} {len(raw)}')
        self.send_response(status)
        self.send_header('Content-Type', ('text/html' if html else 'application/json')+'; charset=utf-8')
        self.send_header('Content-Length',str(len(raw)))
        self.send_header('Cache-Control','no-store')
        self.send_header('X-Content-Type-Options','nosniff')
        self.send_header('Content-Security-Policy',"default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
        self.end_headers()
        self.wfile.write(raw)

    def route(self):
        if self.headers.get('Host') != f'{HOST}:{PORT}' or self.headers.get('Origin',URL) != URL:
            return 403,dict(error='Use the local address printed in the terminal.')
        if self.command == 'GET':
            if self.path in ('/','/index.html'):
                return 200,game.read('index.html').encode()
            if self.path == '/api/state':
                with LOCK:
                    return 200,game.state(game.inspect())
            if self.path == '/api/spin':
                return 405,dict(error='Use the button in the casino.')
        elif self.path == '/api/spin':
            if self.headers.get_content_type() != 'application/json':
                return 415,dict(error='Expected JSON')
            try:
                length = int(self.headers.get('Content-Length',''))
                if not 0 < length <= 2048:
                    raise ValueError
                body = json.loads(self.rfile.read(length),object_pairs_hook=game.unique)
                fields = {'version'}
                if type(body) is not dict or body.keys()!=fields or not all(isinstance(v,str) for v in body.values()):
                    raise ValueError
            except (ValueError,RecursionError):
                return 400,dict(error='Invalid request')
            with LOCK:
                return game.spin(body)
        return 404,dict(error='No such page')

    def do_GET(self):
        try:
            status,data = self.route()
        except (ValueError,OSError,KeyError,TypeError,RecursionError):
            status,data = 500,dict(error='Cannot read lab files. Stop the server and check permissions or use ./reset.sh --all.')
        try:
            self.send(status,data)
        except OSError:
            pass

    do_POST = do_GET

class LocalServer(ThreadingHTTPServer):
    daemon_threads = False
    request_queue_size = 12

def browse():
    if os.getenv('DISPLAY') or os.getenv('WAYLAND_DISPLAY'):
        for name in ('firefox-esr','firefox','xdg-open'):
            if shutil.which(name):
                try:
                    subprocess.Popen([name,URL+'/'],start_new_session=True,stdin=subprocess.DEVNULL,
                                     stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
                    return
                except OSError:
                    continue
    print('Open the URL above manually in your desktop browser.')

def serve():
    game.prepare_log()
    journal.record('INFO','system','Starting AcademyCoin build=4.0 profile=local')
    journal.record('INFO','network',f'Binding listener to {HOST}:{PORT}')
    try:
        server = LocalServer((HOST,PORT),Desk)
    except OSError:
        journal.record('ERROR','network','Cannot open TCP port 7777')
        abort('Cannot listen on TCP 7777. No browser opened.\nCheck for an existing casino or another program using this port.')
    with server:
        journal.record('INFO','network','TCP listener established')
        journal.record('INFO','system','Application startup completed')
        print('AcademyCoin  /  Python server on',URL+'/',flush=True)
        print('KEEP THIS TERMINAL OPEN. Closing it stops the casino.\nOpen a SECOND terminal for commands. Ctrl+C here stops play.')
        browse()
        server.timeout = .2
        try:
            while not os.path.lexists(STOP):
                server.handle_request()
        except KeyboardInterrupt:
            pass
    journal.record('INFO','network','TCP listener closed')
    journal.record('INFO','system','Shutdown complete')
    print('AcademyCoin closed.')

def check_dirs():
    for name in ('.infrastructure','Hints',*(f'Hints/Finding{i:02}' for i in range(1,5))):
        if os.path.lexists(name):
            info = os.lstat(name)
            if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid():
                abort('Unexpected folder or link at '+name+'. Left untouched.')

def main():
    global game, journal
    if os.geteuid()==0 or HOME.is_symlink() or (HOME.resolve()/'.infrastructure')!=Path(__file__).resolve().parent:
        abort('Use your normal account and the installed copy under ~/casino.')
    os.chdir(HOME)
    os.umask(0o077)
    check_dirs()
    safe(PROGRAM+(MARK,STOP,'support.log'))
    if Path(MARK).read_text()!=SIGN:
        abort('Missing installation marker. Check your folder.')
    fd = os.open('.',os.O_RDONLY)
    cmd = sys.argv[1:]
    if cmd == ['uninstall']:
        remove(fd)
        return
    sys.path.insert(0,str(HOME/'.infrastructure'))
    import game, journal
    if cmd not in (['init'],['start'],['reboot'],['reset'],['reset','--all']):
        abort('Use ./start.sh, ./reboot.sh, ./reset.sh [--all] or ./uninstall.sh.')
    if cmd == ['init']:
        # Called only for a new installation while the installer holds the lock.
        if any(os.path.lexists(n) for n in STATE):
            abort('Existing data left intact.')
        game.reset(True)
        return
    if cmd[0]=='reset':
        full = '--all' in cmd
        safe(STATE)
        print('DECLARE CRYPTO BANKRUPTCY')
        print('This replaces game edits.')
        if game.beta_active():
            print('This also removes beta.test.')
        if not confirm('Restore factory data and '+('erase ALL discoveries?' if full else 'keep discoveries?')):
            abort('Cancelled.')
    reserve(fd,cmd[0]!='start')
    if cmd[0]=='reset':
        safe(STATE)
        game.reset(full)
        journal.record('INFO','system','Full reset completed' if full else 'Game data restored')
        print('Factory data restored. Opening the desk.')
    if cmd[0]=='reboot':
        game.prepare_log()
        journal.record('INFO','system','Restart requested')
    serve()

if __name__ == '__main__':
    try:
        main()
    except (ValueError,OSError,TypeError,KeyError):
        abort('Check the installation and file permissions. For damaged progress use ./reset.sh --all.')
''',
'.infrastructure/journal.py': r'''"""Plain text support journal. All times use UTC."""
from datetime import datetime, timezone, timedelta
import os
import stat
import sys
import threading

FILE = 'support.log'
_MUTEX = threading.Lock()
_warned = False


def line(when, level, component, detail):
    return f'{when:%Y-%m-%dT%H:%M:%SZ} {level:<6} {component:<9} {detail}\n'


def history():
    """Replay ten QA sessions with consistent dates, ports and request sizes."""
    today = datetime.now(timezone.utc).replace(hour=8, minute=0, second=0, microsecond=0)
    notes = {
        0: [('INFO','storage','Restored local test fixture, schema=4')],
        1: [('INFO','build','Original educational content sourced from networkmancer.com'),
            ('WARN','build','Attribution retained against marketing department recommendations')],
        2: [('INFO','marketing','Motto approved: Our solution is simple. Never cheat an investor out of an answer. Read the fine print below.')],
        3: [('INFO','features','[Beta Version Deactivated] beta.test not found in the casino directory')],
        4: [('WARN','renderer','Missing preferred typeface, using system fallback')],
        5: [('INFO','features','[Beta Version Active] Internal statistics panel enabled'),
            ('INFO','developer','Remember to delete beta.test before production launch.')],
        6: [('INFO','features','[Beta Version Active] Verified statistics after restart')],
        7: [('INFO','release','Removed test flag. Public interface selected.')],
        8: [('INFO','release','Packaged web assets and checked relative download paths')],
        9: [('INFO','release','Distribution build approved for local installation')],
    }
    for session in range(10):
        when = today - timedelta(days=110-4*session) + timedelta(minutes=(session*53)%347)
        def emit(level, component, detail, elapsed=1):
            nonlocal when
            when += timedelta(seconds=elapsed)
            return line(when, level, component, detail)
        yield emit('INFO','system',f'Starting AcademyCoin build=4.0-rc{1+session//3} profile=qa')
        yield emit('INFO','config','Configuration loaded from working directory')
        yield emit('INFO','storage','Local storage initialized')
        for row in notes[session]:
            yield emit(*row)
        yield emit('INFO','network','Binding listener to 127.0.0.1:7777')
        if session == 4:
            yield emit('ERROR','network','TCP 7777 already in use')
            yield emit('INFO','system','QA restart requested',63)
        yield emit('INFO','network','TCP listener established')
        yield emit('INFO','system','Application startup completed')
        size=49280+session*387
        for visit in range(3):
            yield emit('ACCESS','127.0.0.1',f'"GET / HTTP/1.1" 200 {size}', 5+visit)
            yield emit('ACCESS','127.0.0.1','"GET /api/state HTTP/1.1" 200 129',0)
            if visit==0 and session in (0,1,3):
                yield emit('ACCESS','127.0.0.1','"GET /favicon.ico HTTP/1.1" 404 25',0)
            for turn in range(3+(session+visit)%3):
                wait=3+(turn*7+session*5+visit)%16
                yield emit('INFO','game','Spin recorded',wait)
                yield emit('ACCESS','127.0.0.1',f'"POST /api/spin HTTP/1.1" 200 {159+(session*3+turn)%11}',0)
                if turn%2==0:
                    yield emit('ACCESS','127.0.0.1','"GET /api/state HTTP/1.1" 200 131',3)
            yield emit('INFO','storage','Local save verified',2)
        yield emit('INFO','network','TCP listener closed',13)
        yield emit('INFO','system','Shutdown complete',0)


def record(level, component, detail):
    global _warned
    with _MUTEX:
        try:
            # Open the named file each time so an editor can replace it.
            fd = os.open(FILE, os.O_WRONLY | os.O_APPEND | os.O_NOFOLLOW | os.O_NONBLOCK)
            try:
                info = os.fstat(fd)
                if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or info.st_uid != os.getuid():
                    raise ValueError('Unexpected log')
                os.write(fd, line(datetime.now(timezone.utc), level, component, detail).encode())
            finally:
                os.close(fd)
        except (OSError, ValueError):
            if not _warned:
                print('Cannot append support.log. Check the lab folder and file permissions.', file=sys.stderr)
                _warned = True
''',
'.infrastructure/_NO_CLUES_HERE.txt': r'''THERE ARE NO CLUES IN HERE.
Seriously. This is the casino logic. Leave it as you found it.
We didn't even teach you Python.

Run cd .. to get back to the casino.
''',
}

if target.is_symlink() or (target.exists() and not target.is_dir()):
    raise SystemExit('~/casino must be a directory, not a file or link.')
try:
    target.mkdir(mode=0o700)
    overwrite = False
except FileExistsError:
    overwrite = True

folder = os.open(target,os.O_DIRECTORY | os.O_NOFOLLOW)
os.fchdir(folder)
if overwrite:
    print('A folder called ~/casino has already been detected.')
    print('Continuing will wipe this folder and all game progress.')
    print('ALL DATA IN ~/casino WILL BE LOST, including unrelated files.')
    print('Back up anything you want to keep before continuing.')
    print('Overwrite ~/casino? [y/N] ',end='',flush=True)
    with os.fdopen(3) as answers:
        if answers.readline().strip().lower() not in ('y','yes'):
            raise SystemExit('Cancelled. No files changed.')

def lock():
    try:
        fcntl.flock(folder,fcntl.LOCK_EX | fcntl.LOCK_NB)
        return True
    except BlockingIOError:
        return False

if not lock():
    # Ask this folder's running casino to close as it would on reboot.
    stop = Path('.academycoin-stop')
    if overwrite and not os.path.lexists(stop):
        stop.touch(exist_ok=False)
    for _ in range(80):
        time.sleep(.05)
        if lock():
            break
    else:
        raise SystemExit('Folder in use. Stop the server with Ctrl+C and try again.')

if overwrite:
    if target.is_symlink() or not os.path.samestat(os.fstat(folder),target.stat()):
        raise SystemExit('Folder changed. Please try again.')
    # Keep the locked directory. Never descend through symbolic links.
    for parent, dirs, _ in os.walk('.',followlinks=False):
        if any(os.path.ismount(os.path.join(parent,d)) for d in dirs):
            raise SystemExit('Unexpected mount inside ~/casino. Nothing deleted.')
    for item in Path('.').iterdir():
        if item.is_symlink() or not item.is_dir():
            item.unlink()
        else:
            shutil.rmtree(item)
marker.write_text(sign)
for d in {Path(n).parent for n in payload}:
    d.mkdir(mode=0o700,parents=True,exist_ok=True)
for name,source in payload.items():
    with tempfile.NamedTemporaryFile('w',dir='.',delete=False,encoding='utf8') as f:
        f.write(source)
    os.chmod(f.name,0o500 if name.endswith('.sh') else 0o400)
    os.replace(f.name,name)
subprocess.run([sys.executable,'-I','-B','.infrastructure/desk.py','init'],check=True)
ACADEMYCOIN_INSTALL
cd -- "$HOME/casino"
printf '\nAcademyCoin 4.0 installed in ~/casino\n'
if [[ ${1-} == --install-only ]]; then exit 0; fi
printf 'Starting the casino. Manual restart only: cd ~/casino && ./start.sh\n\n'
exec ./start.sh
