/* ===== CONFIGURAÇÃO =====
   Deixe vazio para o MODO DEMONSTRAÇÃO (dados salvos só neste navegador).
   Para usar o banco real, preencha com a URL e a chave ANON do Supabase.
   NUNCA coloque a chave service_role aqui. */
const CFG={SUPABASE_URL:'https://govhyqoffbcxthekpzsc.supabase.co',SUPABASE_KEY:'sb_publishable_-eWoEjVgHW78_mUxklK8aQ_WS6qtnun'};
const DEMO=!CFG.SUPABASE_URL||!CFG.SUPABASE_KEY;

const $=s=>document.querySelector(s),R=$('#root');
const esc=s=>String(s==null?'':s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const rid=()=>'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g,c=>{const r=Math.random()*16|0;return(c=='x'?r:r&3|8).toString(16)});
const money=v=>v==null||v===''?'—':Number(v).toLocaleString('pt-BR',{style:'currency',currency:'BRL'});
const dt=v=>v?new Date(v).toLocaleDateString('pt-BR'):'—';
const toast=(m,e)=>{const t=$('#toast');t.textContent=m;t.className='show'+(e?' err':'');clearTimeout(toast.t);toast.t=setTimeout(()=>t.className='',3500)};
const msg=x=>x.code==='42501'?'Sem permissão para esta ação (confira o login e as políticas do banco).':x.code==='23505'?'Documento ou e-mail já cadastrado.':x.message||'Erro inesperado';

const T=['pedido','cotacao','ticket','sinistro','avaliacao'];
const D=Object.fromEntries(T.map(t=>[t,[]]));
const DEF={pedido:{status:'CRIADO'},cotacao:{status:'SOLICITADA'},ticket:{status:'ABERTO',prioridade:'MEDIA'},sinistro:{status:'REGISTRADO'}};
const NEXT={CRIADO:'EM_SEPARACAO',EM_SEPARACAO:'EM_TRANSITO',EM_TRANSITO:'ENTREGUE'};
const ST={CRIADO:'Criado',EM_SEPARACAO:'Em separação',EM_TRANSITO:'Em trânsito',ENTREGUE:'Entregue',CANCELADO:'Cancelado',SOLICITADA:'Solicitada',RESPONDIDA:'Respondida',ACEITA:'Aceita',ABERTO:'Aberto',EM_ATENDIMENTO:'Em atendimento',AGUARDANDO_CLIENTE:'Aguardando cliente',RESOLVIDO:'Resolvido',FECHADO:'Fechado',REGISTRADO:'Registrado',EM_ANALISE:'Em análise',APROVADO:'Aprovado',NEGADO:'Negado',INDENIZADO:'Indenizado'};
const badge=s=>`<span class="b ${['ENTREGUE','RESOLVIDO','FECHADO','APROVADO','INDENIZADO','ACEITA'].includes(s)?'ok':['CANCELADO','NEGADO'].includes(s)?'er':'wa'}">${ST[s]||s}</span>`;
let sb,cli;

/* ===== Camada de dados: localStorage (demo) ou Supabase ===== */
const S={get:t=>{try{return JSON.parse(localStorage.getItem('sl_'+t))||[]}catch(e){return[]}},set:(t,v)=>{try{localStorage.setItem('sl_'+t,JSON.stringify(v))}catch(e){}}};
const db={
 async list(t){if(DEMO)return S.get(t).sort((a,b)=>b.criado_em.localeCompare(a.criado_em));
  const{data,error}=await sb.from(t).select('*').order('criado_em',{ascending:false});if(error)throw error;return data},
 async add(t,row){if(DEMO){const a=S.get(t),r={id:rid(),criado_em:new Date().toISOString(),...DEF[t],...row};if(t==='pedido')r.numero=1001+a.length;a.push(r);S.set(t,a);return r}
  const{data,error}=await sb.from(t).insert(row).select().single();if(error)throw error;return data},
 async upd(t,id,p){
  if(DEMO){
    const a=S.get(t);
    Object.assign(a.find(x=>x.id===id),p);
    S.set(t,a);
    return;
  }

  const {data,error}=await sb.from(t).update(p).eq('id',id).select().single();
  if(error)throw error;
  return data;
}};
const load=async()=>{const r=await Promise.all(T.map(t=>db.list(t)));T.forEach((t,i)=>D[t]=r[i])};

/* ===== Componentes ===== */
const fld=(n,l,t='text',o=[],req=1,w='',x='')=>`<label class="${w}">${l}${t==='select'?`<select name="${n}"${req?' required':''}>${o.map(v=>`<option value="${esc(v[0])}">${esc(v[1])}</option>`).join('')}</select>`:t==='textarea'?`<textarea name="${n}" rows="3"${req?' required':''}></textarea>`:`<input name="${n}" type="${t}"${t==='number'?' step="any" min="0"':''}${req?' required':''} ${x}>`}</label>`;
const form=(a,f,b)=>`<form data-act="${a}" class="fg">${f.join('')}<button class="btn pr wide">${b}</button></form>`;
const tbl=(h,r,e)=>r.length?`<div class="tw"><table><thead><tr>${h.map(x=>`<th>${x}</th>`).join('')}</tr></thead><tbody>${r.map(x=>`<tr>${x.map(c=>`<td>${c}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`:`<p class="empty">${e}</p>`;
const head=(t,s)=>`<div class="hd"><h1>${t}</h1><p class="mu">${s}</p></div>`;
const rota=p=>`${esc(p.origem_cidade)}/${esc(p.origem_uf)} → ${esc(p.destino_cidade)}/${esc(p.destino_uf)}`;
const stars=n=>'★'.repeat(n)+'☆'.repeat(5-n);
const pOpts=(f=()=>1)=>D.pedido.filter(f).map(p=>[p.id,`#${p.numero} · ${p.destino_cidade}/${p.destino_uf}`]);
const UF='maxlength="2" style="text-transform:uppercase"';
const ROTA=()=>[fld('origem_cidade','Cidade de origem'),fld('origem_uf','UF de origem','text',[],1,'',UF),fld('destino_cidade','Cidade de destino'),fld('destino_uf','UF de destino','text',[],1,'',UF),fld('descricao_carga','Descrição da carga','text',[],1,'wide'),fld('peso_kg','Peso (kg)','number'),fld('valor_declarado','Valor declarado (R$)','number',[],0)];
const modal=h=>{$('#mb').innerHTML=h+'<button class="btn gh wide" style="margin-top:14px;width:100%" data-do="x">Fechar</button>';$('#m').classList.add('on')};

function track(id){const p=D.pedido.find(x=>x.id===id),K=['CRIADO','EM_SEPARACAO','EM_TRANSITO','ENTREGUE'],L=['Pedido criado','Em separação (WMS)','Em trânsito','Entregue'],i=K.indexOf(p.status);
 modal(`<h3>Rastreamento · Pedido #${p.numero}</h3><p class="mu">Simulado a partir do status do pedido. A integração real depende do módulo de Rastreamento.</p>${p.status==='CANCELADO'?'<p style="margin-top:14px">'+badge('CANCELADO')+'</p>':`<ol class="tl">${L.map((l,k)=>`<li class="${k<=i?'on':''}">${l}</li>`).join('')}</ol>`}`)}

/* ===== Telas ===== */
const V={
dash(){const at=D.pedido.filter(p=>!['ENTREGUE','CANCELADO'].includes(p.status)).length,ab=D.ticket.filter(t=>!['RESOLVIDO','FECHADO'].includes(t.status)).length,n=D.avaliacao.length?(D.avaliacao.reduce((s,a)=>s+a.nota,0)/D.avaliacao.length).toFixed(1):'—';
 return`<div class="hero"><h1>Olá, ${esc(cli.nome.split(' ')[0])}! 👋</h1><p>Cotações, pedidos, entregas e suporte em um só lugar.</p><div style="margin-top:18px;display:flex;gap:10px;flex-wrap:wrap"><a class="btn" style="background:#fff;color:#4f46e5;text-decoration:none" href="#cotacoes">Solicitar cotação</a><a class="btn gh" style="color:#fff;text-decoration:none" href="#pedidos">Criar pedido</a></div></div>
 <div class="stats">${[[at,'Pedidos em andamento'],[D.cotacao.length,'Cotações'],[ab,'Chamados abertos'],[D.sinistro.length,'Sinistros'],[n,'Nota média']].map(([v,l])=>`<div class="st"><b>${v}</b><span>${l}</span></div>`).join('')}</div>
 <div class="card"><h3>Últimos pedidos</h3>${tbl(['Nº','Rota','Status'],D.pedido.slice(0,4).map(p=>['#'+p.numero,rota(p),badge(p.status)]),'Nenhum pedido ainda. Crie o primeiro em Pedidos.')}</div>`},
pedidos(){return head('Pedidos','Crie e acompanhe seus pedidos de transporte')+`<div class="card"><h3>Novo pedido</h3>${form('pedido',ROTA(),'Criar pedido')}</div>
 <div class="card"><h3>Meus pedidos</h3>${tbl(['Nº','Rota','Carga','Peso','Status','Ações'],D.pedido.map(p=>['#'+p.numero,rota(p),esc(p.descricao_carga),p.peso_kg+' kg',badge(p.status),`<button class="btn gh sm" data-do="track" data-id="${p.id}">Rastrear</button>${DEMO&&NEXT[p.status]?` <button class="btn gh sm" data-do="advP" data-id="${p.id}">⏩ avançar (demo)</button>`:''}`]),'Nenhum pedido ainda.')}</div>`},
cotacoes(){return head('Cotações','Solicite uma estimativa de preço e prazo')+`<div class="card"><h3>Nova cotação</h3>${form('cotacao',ROTA(),'Solicitar cotação')}</div>
 <div class="card"><h3>Minhas cotações</h3>${tbl(['Data','Rota','Carga','Valor estimado','Status'],D.cotacao.map(c=>[dt(c.criado_em),rota(c),esc(c.descricao_carga),money(c.valor_estimado),badge(c.status)]),'Nenhuma cotação ainda.')}</div>`},
chamados(){return head('Atendimento (SAC)','Abra um chamado e acompanhe o andamento')+`<div class="card"><h3>Novo chamado</h3>${form('ticket',[fld('pedido_id','Pedido relacionado (opcional)','select',[['','Nenhum'],...pOpts()],0),fld('categoria','Categoria','select',[['DUVIDA','Dúvida'],['RECLAMACAO','Reclamação'],['SOLICITACAO','Solicitação'],['OUTRO','Outro']]),fld('assunto','Assunto','text',[],1,'wide'),fld('descricao','Descrição','textarea',[],1,'wide')],'Abrir chamado')}</div>
 <div class="card"><h3>Meus chamados</h3>${tbl(['Data','Assunto','Categoria','Status',''],D.ticket.map(t=>[dt(t.criado_em),esc(t.assunto),ST[t.categoria]||esc(t.categoria),badge(t.status),DEMO&&!['RESOLVIDO','FECHADO'].includes(t.status)?`<button class="btn gh sm" data-do="advT" data-id="${t.id}">✔ resolver (demo)</button>`:'']),'Nenhum chamado ainda.')}</div>`},
sinistros(){return head('Sinistros','Registre avarias, extravios ou faltas de carga')+`<div class="card"><h3>Registrar sinistro</h3>${D.pedido.length?form('sinistro',[fld('pedido_id','Pedido','select',pOpts()),fld('tipo','Tipo','select',[['AVARIA','Avaria'],['EXTRAVIO','Extravio'],['FALTA','Falta'],['OUTRO','Outro']]),fld('descricao','O que aconteceu?','textarea',[],1,'wide'),fld('valor','Prejuízo estimado (R$)','number',[],0)],'Registrar sinistro'):'<p class="empty">Crie um pedido antes de registrar um sinistro.</p>'}</div>
 <div class="card"><h3>Meus sinistros</h3>${tbl(['Data','Pedido','Tipo','Prejuízo','Status'],D.sinistro.map(s=>{const p=D.pedido.find(x=>x.id===s.pedido_id);return[dt(s.criado_em),p?'#'+p.numero:'—',esc(s.tipo),money(s.valor_estimado_prejuizo),badge(s.status)]}),'Nenhum sinistro registrado.')}</div>`},
avaliacoes(){const jaP=D.avaliacao.map(a=>a.pedido_id),jaT=D.avaliacao.map(a=>a.ticket_id),
 op=[...D.pedido.filter(p=>p.status==='ENTREGUE'&&!jaP.includes(p.id)).map(p=>['ENTREGA:'+p.id,`Entrega do pedido #${p.numero}`]),...D.ticket.filter(t=>['RESOLVIDO','FECHADO'].includes(t.status)&&!jaT.includes(t.id)).map(t=>['ATENDIMENTO:'+t.id,`Atendimento: ${t.assunto}`])];
 return head('Avaliações','Conte como foi sua experiência')+`<div class="card"><h3>Nova avaliação</h3>${op.length?form('avaliacao',[fld('alvo','O que avaliar','select',op,1,'wide'),fld('nota','Nota','select',[[5,'★★★★★ Excelente'],[4,'★★★★☆ Bom'],[3,'★★★☆☆ Regular'],[2,'★★☆☆☆ Ruim'],[1,'★☆☆☆☆ Péssimo']],1,'wide'),fld('comentario','Comentário (opcional)','textarea',[],0,'wide')],'Enviar avaliação'):'<p class="empty">Você pode avaliar entregas concluídas e atendimentos resolvidos. Nada disponível no momento.</p>'}</div>
 <div class="card"><h3>Minhas avaliações</h3>${tbl(['Data','Tipo','Nota','Comentário'],D.avaliacao.map(a=>[dt(a.criado_em),a.tipo==='ENTREGA'?'Entrega':'Atendimento',`<span style="color:#f59e0b">${stars(a.nota)}</span>`,esc(a.comentario||'—')]),'Nenhuma avaliação ainda.')}</div>`}};
const NAV=[['dash','🏠','Início'],['pedidos','📦','Pedidos'],['cotacoes','💲','Cotações'],['chamados','🎧','Chamados'],['sinistros','⚠️','Sinistros'],['avaliacoes','⭐','Avaliações']];

/* ===== Estrutura, login e ações ===== */
function start(){R.innerHTML=`<div class="app"><aside><div class="logo">🚚 SIG-Log<small>Customer</small></div><nav>${NAV.map(([k,i,l])=>`<a href="#${k}" data-k="${k}">${i}<span>${l}</span></a>`).join('')}</nav><div class="me"><b>${esc(cli.nome)}</b><span>${esc(cli.email)}</span><button class="btn gh" data-do="out">${DEMO?'Apagar dados demo':'Sair'}</button></div></aside><main>${DEMO?'<div class="demo">Modo demonstração: os dados ficam só neste navegador. Para usar o banco real, preencha CFG no início do arquivo app.js com a URL e a chave anon do Supabase.</div>':''}<div id="v"></div></main></div>`;draw()}
async function draw(){const k=location.hash.slice(1)||'dash',v=V[k]?k:'dash';try{await load()}catch(x){toast(msg(x),1)}$('#v').innerHTML=V[v]();document.querySelectorAll('nav a').forEach(a=>a.classList.toggle('on',a.dataset.k===v))}
addEventListener('hashchange',()=>$('#v')&&draw());
const auth=h=>{R.innerHTML=`<div class="auth"><div class="card">${h}</div></div>`};
function showLogin(){auth(`<div class="logo c">🚚 SIG-Log<small>Customer</small></div><p class="mu c" style="margin-bottom:16px">Portal do Cliente</p><form data-act="login" class="fg one">${fld('email','E-mail','email')}${fld('password','Senha','password',[],1,'','minlength="6"')}<button class="btn pr">Entrar</button><button type="button" class="btn gh" data-do="showSignup">Criar conta</button></form>`)}
function showSignup(){auth(`<h3 style="margin-bottom:14px">Criar conta</h3><form data-act="signup" class="fg one">${fld('email','E-mail','email')}${fld('password','Senha (mínimo 6 caracteres)','password',[],1,'','minlength="6"')}${fld('password2','Confirmar senha','password',[],1,'','minlength="6"')}${fld('tipo_pessoa','Tipo','select',[['PF','Pessoa física'],['PJ','Pessoa jurídica']])}${fld('nome','Nome ou razão social')}${fld('documento','CPF ou CNPJ (somente números)')}${fld('telefone','Telefone','tel',[],0)}<button class="btn pr">Criar conta</button><button type="button" class="btn gh" data-do="showLogin">Já tenho conta</button></form>`)}
async function mkCli(u,d){const{data,error}=await sb.from('cliente').insert({tipo_pessoa:d.tipo_pessoa,nome:d.nome,documento:String(d.documento).replace(/\D/g,''),telefone:d.telefone||null,email:u.email,auth_user_id:u.id}).select().single();if(error)throw error;cli=data;start()}
function showCad(u){window._u=u;auth(`<h3 style="margin-bottom:14px">Complete seu cadastro</h3><form data-act="cad" class="fg one">${fld('tipo_pessoa','Tipo','select',[['PF','Pessoa física'],['PJ','Pessoa jurídica']])}${fld('nome','Nome ou razão social')}${fld('documento','CPF ou CNPJ (somente números)')}${fld('telefone','Telefone','tel',[],0)}<button class="btn pr">Salvar e entrar</button></form>`)}
async function afterLogin(u){const{data}=await sb.from('cliente').select('*').eq('auth_user_id',u.id).maybeSingle();if(data){cli=data;return start()}
 let p=null;try{p=JSON.parse(localStorage.getItem('sl_pend_'+u.email))}catch(e){}
 if(p){try{await mkCli(u,p);localStorage.removeItem('sl_pend_'+u.email);return}catch(x){toast(msg(x),1)}}
 showCad(u)}

const rowFrom=d=>({cliente_id:cli.id,origem_cidade:d.origem_cidade,origem_uf:d.origem_uf.toUpperCase(),destino_cidade:d.destino_cidade,destino_uf:d.destino_uf.toUpperCase(),descricao_carga:d.descricao_carga,peso_kg:+d.peso_kg,valor_declarado:d.valor_declarado?+d.valor_declarado:null});
const acts={
 pedido:d=>db.add('pedido',rowFrom(d)),
 cotacao:d=>db.add('cotacao',rowFrom(d)),
 ticket:d=>db.add('ticket',{cliente_id:cli.id,pedido_id:d.pedido_id||null,categoria:d.categoria,assunto:d.assunto,descricao:d.descricao}),
 sinistro:d=>db.add('sinistro',{cliente_id:cli.id,pedido_id:d.pedido_id,tipo:d.tipo,descricao:d.descricao,valor_estimado_prejuizo:d.valor?+d.valor:null}),
 avaliacao:d=>{const[tp,id]=d.alvo.split(':');return db.add('avaliacao',{cliente_id:cli.id,tipo:tp,[tp==='ENTREGA'?'pedido_id':'ticket_id']:id,nota:+d.nota,comentario:d.comentario||null})},
 async login(d){const{data,error}=await sb.auth.signInWithPassword(d);if(error)throw new Error(/confirm/i.test(error.message)?'Confirme seu e-mail antes de entrar (veja a caixa de entrada e o spam).':'E-mail ou senha inválidos');afterLogin(data.user)},
 async cad(d){await mkCli(window._u,d)},
 async signup(d){if(d.password!==d.password2)throw new Error('As senhas não coincidem. Digite a mesma senha nos dois campos.');const{data,error}=await sb.auth.signUp({
  email:d.email,
  password:d.password,
  options:{
    emailRedirectTo:'http://127.0.0.1:5500/frontend/index.html'
  }
})
  if(data.session)return mkCli(data.user,x);try{localStorage.setItem('sl_pend_'+d.email,JSON.stringify(x))}catch(e){}toast('Conta criada! Confirme o e-mail e depois entre: seu cadastro será concluído sozinho.');showLogin()}};
document.addEventListener('submit',async e=>{const f=e.target.closest('form[data-act]');if(!f)return;e.preventDefault();const a=f.dataset.act;
 try{await acts[a](Object.fromEntries(new FormData(f)));if(!['login','cad','signup'].includes(a)){toast('Salvo com sucesso!');draw()}}catch(x){toast(msg(x),1)}});
document.addEventListener('click',async e=>{
 if(e.target.id==='m')return $('#m').classList.remove('on');
 const b=e.target.closest('[data-do]');if(!b)return;const a=b.dataset.do,id=b.dataset.id;
 try{
  if(a==='x')$('#m').classList.remove('on');
  else if(a==='track')track(id);
  else if(a==='advP'){await db.upd('pedido',id,{status:NEXT[D.pedido.find(p=>p.id===id).status]});draw()}
  else if(a==='advT'){await db.upd('ticket',id,{status:'RESOLVIDO'});draw()}
  else if(a==='out'){if(DEMO){T.forEach(t=>S.set(t,[]));draw();toast('Dados da demonstração apagados')}else{await sb.auth.signOut();showLogin()}}
  else if(a==='showSignup')showSignup();
  else if(a==='showLogin')showLogin();
 }catch(x){toast(msg(x),1)}});

if(DEMO){cli={id:'demo',nome:'Cliente Demonstração',email:'demo@siglog.local'};start()}
else{sb=supabase.createClient(CFG.SUPABASE_URL,CFG.SUPABASE_KEY);sb.auth.getSession().then(({data})=>data.session?afterLogin(data.session.user):showLogin())}
