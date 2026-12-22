# Volux — Diário de progresso

Registro do que foi feito em cada sessão, para retomar de onde parou.

## Sessão de 15/10/2026

### Feito
1. **Junção das versões** — o commit de 14/10 (roteiro de entrega, painel TV, README) foi integrado ao trabalho local de segurança:
   - só a pasta `public/` é acessível pelo navegador (data.json, users.json e backups dão 404);
   - login bloqueia 15 min após 5 senhas erradas;
   - todo dado de pedido mostrado na tela passa por `esc()` (inclusive roteiro e painel TV).
2. **Volux como aplicativo** — atalhos **Volux** e **Volux TV** na área de trabalho (`Volux.vbs`, ícones `public/volux.ico` e `public/volux-tv.ico`). Ligam o servidor escondido e abrem em janela própria. O app também é instalável pelo navegador ou celular (`manifest.webmanifest`).
3. **Análise de mercado** — comparação com sistemas de separação/WMS. Lista de prioridades:
   1. 🔴 Sincronização: dois aparelhos salvando ao mesmo tempo apagavam o trabalho um do outro — **FEITO**
   2. 🟠 Registrar quem marcou cada item e quando — **FEITO**
   3. 🟠 Conferência por bip (bipar a peça marca o item; peça errada bloqueia) — **FEITO**
   4. 🟠 Estoque integrado (baixa automática ao concluir o pedido, entradas e saídas) — **FEITO**
   5. 🟡 Prioridade/urgente e ordenar por prazo — **FEITO (29/10)**
   6. 🟡 Localização das peças (prateleira/corredor) — **FEITO (29/10)**
   7. 🟡 Produtividade (tempo por pedido, itens por pessoa, gráficos)
   8. 🟡 Exportar para Excel
   9. 🟡 Inventário rotativo
   - Depois: integração com o Questor, etiqueta de volume e transportadora.
4. **Sincronização (item 1)** — `public/sync.js` + `/api/patch` + `/api/rev`. Cada aparelho envia só o que mudou, o servidor mescla item a item e a tela puxa as novidades a cada 4 s sem fechar cards. Testado com 2 usuários ao mesmo tempo: 12 testes de API mais o teste no navegador.
5. **Quem marcou (item 2)** — cada item guarda `por`/`em`, mostrados embaixo do item ("Fulano · 14:32"). O pedido guarda `criadoPor`, `iniciadoEm/Por` e `concluidoPor`, que aparecem no histórico.

6. **Conferência por bip (item 3)** — com o pedido aberto, bipar a peça marca o item. Peça errada mostra "PEÇA ERRADA" e não marca nada. Os códigos ficam em Catálogo › Código de barras (ou no Estoque, pela descrição). Testado no navegador: peça certa, repetida, errada, desconhecida e sem pedido aberto.
7. **Estoque integrado (item 4)** — servidor `/api/estoque/movimento`. Baixa automática ao concluir o pedido, sem duplicar. Botões + Entrada / − Saída, histórico de movimentações, colunas Reservado/Disponível e edição manual registrada como "Ajuste". Testado: duas saídas simultâneas foram somadas corretamente.

### Para usar no dia a dia
- **Cadastrar os códigos de barras** das peças em Catálogo › Código de barras (é só bipar no campo).
- **Ligar o estoque aos itens:** o item de estoque precisa ter o mesmo código de barras da peça ou a descrição igual ao nome do item no pedido.
- Abas antigas abertas antes da atualização mostram "O Volux foi atualizado. Recarregue a página (F5)".

### Próximos passos (itens 5 a 9 da lista)
5. Prioridade/urgente e ordenar por prazo
6. Localização das peças (prateleira/corredor)
7. Produtividade (tempo por pedido, itens por pessoa, gráficos), já que os dados de quem/quando estão sendo gravados
8. Exportar para Excel
9. Inventário rotativo

## Sessão de 16/10/2026
- **Estoque:** clicar nos cards (Total de Itens, Em Estoque, Estoque Baixo, Sem Estoque) filtra a lista. O card ativo fica destacado e clicar nele de novo volta para "Todos".
- **Atualização automática:** quando o Volux é atualizado, as telas abertas recarregam sozinhas (assim que ninguém estiver digitando ou com janela aberta). `/api/rev` devolve `app` = data do arquivo da tela.
- **Painel:** clicar nos cards (Em Aberto, Concluídos, Aguardando, Separando, Prontos) mostra a lista desses pedidos logo abaixo; clicar num pedido abre ele (concluído abre o detalhe do histórico). Só o Painel e o Estoque têm cards de números; nas outras abas, perguntar ao usuário o que ele quer clicável.
- **Roteiro pelas rodovias:** a rota agora segue as estradas (serviço gratuito OSRM, dados do OpenStreetMap), com km e tempo de viagem reais por trecho, ordem das entregas otimizada pela estrada e botão "Abrir no Google Maps". Sem internet, volta para a linha reta com aviso. Destinos escritos de forma bagunçada (ex.: "MOSSORO RN CEP: 59610-210") agora são localizados.

### O que foi pedido nesta sessão (em ordem)
1. "na função estoque, quero que dê para eu clicar nos itens" (ex.: clicar em Estoque Baixo e ver só o estoque baixo) — feito.
2. "ainda não arrumou a parte do estoque" — o código já estava no ar, mas a janela aberta mostrava a versão antiga. Solução: recarregamento automático das telas.
3. "fazer essa mesma função em todas as opções do sistema, agora na parte do painel" — feito.
4. Print do roteiro com a linha reta passando por dentro do rio: "quero a rota certa passando pelas rodovias" — feito.
5. "salva tudo no GitHub, vou abrir em outro computador" — tudo enviado.

### Detalhes técnicos
- Rota: 2 consultas ao OSRM público (`router.project-osrm.org`): `/trip` com `overview=false` para a ordem das entregas e `/route` com `geometries=polyline` para o desenho (geojson completo pesava ~500 KB e demorava 60 s). Decodificador `decodificarPolyline()` no HTML. Tempo de viagem é de carro (caminhão demora mais).
- Teste do roteiro com os 3 pedidos reais: Paranavaí → Teresina 2805 km → Fortaleza 593 km → Mossoró 237 km (≈ 8 s para calcular).
- Correções de segurança aproveitadas: `esc()` em "Itens mais pendentes" do Painel e no destino/modelos do Histórico.

### Abrir em outro computador
- `git clone https://github.com/almeidadasilvavitorhugo525-ai/seplab` → `npm install` → `node server.js` → http://localhost:3000.
- `data.json` (pedidos/estoque/histórico) e `users.json` (usuários/senhas) **não vão pelo GitHub** (dados de clientes e senhas). Copiar por pen drive para a pasta do projeto, ou acessar este computador pela rede (IP:3000) para usar os mesmos dados.

## Sessão de 19/10/2026
- **Observação da separação:** pedido do usuário: "um campo de observação para escrever o status do pedido, ex.: tenho que separar 3 máquinas mas só tenho 2 — já separei 2 e falta uma". Cada pedido tem o campo "Observação da separação" dentro do card (salva sozinho ao parar de digitar, grava quem e quando). Aparece:
  - no cabeçalho do card mesmo fechado;
  - na lista do Painel;
  - no painel da TV;
  - no detalhe do Histórico depois de concluído.
  Campos: `obsSeparacao`, `obsSeparacaoEm`, `obsSeparacaoPor`. É diferente do `obs` (observação que vem do pedido).
- **Pegar os pedidos (papel sem código):** protótipo aprovado em https://claude.ai/artifact/4XNCZMQSM8thC1jzdzsotx e colocado no Volux:
  - **Etiqueta do pedido (100 × 50 mm):** sai ao salvar um pedido novo (opção "Imprimir etiqueta do pedido ao salvar", lembrada por aparelho) e pelo botão "Etiqueta do Pedido" no card. Tem número grande, cliente, cidade, **data de criação** (pedido do usuário: no lugar da data de envio), código de barras do número e QR. Cola no papel do pedido.
  - **QR:** abre `http://IP-DA-REDE:3000/separacao-pedidos_1.html#pedido=NUMERO`; o Volux abre o pedido sozinho (`abrirPedidoDaUrl`). IP vem de `/api/network-info`.
  - **Etiqueta de carregamento (A4):** cópia do modelo do Canva do usuário (imagem "ANA CAROLINA (3).png"; desenho dos óculos recortado em `public/etiqueta-oculos.png`, fonte League Spartan). Abre sozinha quando o pedido chega a 100%: pergunta **volumes** e **nº da nota fiscal** (e telefone/bairro), imprime **uma folha por volume** ("VOLUMES: 3" + rodapé "NF 012345 · VOLUME 1 DE 3"), depois pergunta se move para o histórico. Também pelo botão no card (100%) e no detalhe do Histórico.
  - Campos novos no pedido: `telefone`, `bairro` (cadastro e edição), `volumes`, `notaFiscal`.
  - Ainda não confirmado pelo usuário: se a etiqueta do pedido vai em impressora de etiqueta ou folha A4 (hoje o tamanho da página é 100 × 50 mm).

## Sessão de 21/10/2026

**Pedido:** "no mapa, quero que apareça onde está o gerador TL JR que entregamos para a VS Lab; quando eu escolher Fusion, aparecem todas as Fusion que vendemos".

**Feito:** aba **Mapa** reformulada:
- Mostra **todas** as máquinas dos pedidos (antes só apareciam as com nº de série e pino marcado à mão, por isso o mapa ficava vazio).
- Filtro de produto com a quantidade vendida de cada um (ex.: "Blocadora Fusion (6)"); filtro "entregues / em separação".
- Pino verde = entregue (Histórico), laranja = em separação; número no pino = quantidade de máquinas daquele pedido.
- Pedidos sem pino são localizados sozinhos pelo endereço/cidade/CEP (Nominatim, 1 por segundo) e o resultado fica salvo no pedido (`p.geo` com `chave` do endereço; se o endereço mudar, localiza de novo; falha tenta de novo após 1 dia). O Roteiro também aproveita esse local salvo.
- Lista abaixo do mapa: "6 Blocadora Fusion em 5 clientes" com cliente, cidade, máquinas e data de entrega; clicar centraliza o mapa e abre a ficha.
- Busca por nº de série (da máquina ou dos itens) ou nome do cliente.

**Conversas:** criado repo privado `conversas-claude` com `salvar_conversas.py`; falta o usuário rodar o primeiro salvamento e o `schtasks` (o Claude Code bloqueou rodar daqui).
- **Mapa limpo** (pedido do usuário: "deixar o mapa limpo, e as informações aparecem só quando eu quiser"): botão "Mostrar informações / Mapa limpo" (lembrado em `localStorage` `volux_mapa_limpo`, padrão = limpo). No modo limpo só aparecem os pinos; clicar num pino abre um balão com cliente, cidade, máquinas e "Ver detalhes".

## Sessão de 29/10/2026

**Retomada e salvamento:** criado o comando `/seplab` (retoma o projeto lendo este arquivo, o Git e a última conversa salva) e o atalho "Continuar Projeto Seplab.bat" na Área de Trabalho. A tarefa do Windows "Salvar Conversa Seplab" roda `salvar-conversa.ps1` a cada 30 min e guarda as conversas em `backup-conversas\` (fora do Git, pode ter dados de clientes).

**Item 5 — Prioridade e prazo** (pedido do usuário: "pode começar pelo item 5"):
- Botão de bandeira no card do pedido marca/desmarca **Urgente** (grava quem e quando: `prioridade`, `prioridadeEm`, `prioridadePor`). Também dá para marcar no cadastro e na edição ("Pedido urgente").
- Lista de pedidos ordenada por **urgentes primeiro → prazo de envio mais próximo → sem data**; prontos (100%) vão para o fim. Seletor "Ordem: urgentes e prazo / mais recentes" (lembrado no aparelho, `volux_ordem_pedidos`).
- Filtro novo **Urgentes** com a contagem; selo vermelho "Urgente" no card e nas listas do Painel.
- A data de envio mostra quanto falta: "hoje", "amanhã", "em 3 dias" ou "X dias de atraso" (em vermelho quando falta 1 dia ou menos).
- **Painel da TV:** urgentes no topo com a faixa vermelha "URGENTE" piscando; depois separando, aguardando e prontos, cada grupo pelo prazo.
- Testado numa cópia na porta 3999: o urgente sobe para o topo sem fechar o card aberto, fica gravado no servidor, e a TV mostra em primeiro.

**Próximo:** item 6 (localização das peças: prateleira/corredor). Ainda pendente: confirmar se a etiqueta do pedido vai em rolo ou A4.

## Sessão de 29/10/2026
- Criado o comando `/seplab` e o salvamento automático das conversas (tarefa "Salvar Conversa Seplab", minutos :28 e :58, pasta `backup-conversas/` fora do Git).
- **Tela de Pedidos mais profissional** — pedido do usuário: "assim ela está ficando muito minimizada" e "parece uma coisa muito de iniciante, quero algo mais profissional". Hoje a tela usa só ~1140 px no centro de um monitor de 1870 px, com letras pequenas e tudo em caixa alta condensada.
  - Protótipo com 2 propostas: https://claude.ai/artifact/JCEnqSu3bE4M7shau5MFNq
    - **A · Lista + painel lateral:** menu lateral escuro, indicadores, lista em tabela (pedido, cliente/máquinas, destino, prazo, barra de separação, situação) e o checklist do pedido aberto num painel à direita.
    - **B · Quadro por etapa:** colunas Aguardando / Separando / Prontos para carregar.
  - Pendente: o usuário escolher A ou B (ou misturar) antes de mexer no código.
  - Atenção: outra janela do Claude estava mexendo em `separacao-pedidos_1.html` e `tv.html` ao mesmo tempo (urgentes/ordem por prazo). Ela já fez o commit `22e1d97` (item 5 feito); o novo layout tem que manter o filtro Urgentes e a ordem por prazo.
- Usuário: "será que conseguimos deixar mais profissional?" → criada a **C · Versão refinada** no mesmo protótipo (abaixo da A): menu lateral claro, barra superior com caminho e busca/bipe (F2), indicadores num bloco só, abas com contagem, tabela com sigla do cliente, prazo com "vencido há X dias", situação discreta e menu "⋯"; painel do pedido com resumo, abas Checklist/Detalhes/Atividade, itens feitos riscados e botões fixos "Etiqueta do pedido" / "Bipar próximo item". Botão Lista/Quadro junta a A e a B. Pendente: aprovação para aplicar no Volux.

**Item 6 — Localização das peças** (pedido do usuário: "verifica o que está faltando, e pode continuar"):
- **Catálogo › Peso & Medidas:** coluna nova **Local** (ex.: `A-03` = corredor A, prateleira 3), com sugestão dos locais já usados; a busca também acha pelo local; contador "X de Y itens com local". Campo `catalogoItens[nome].local`.
- **Estoque:** campo "Local no almoxarifado" no cadastro/edição e coluna Local na tabela (`estoque.itens[].local`). Vale quando o item não tem local no Catálogo.
- **Checklist do pedido:** cada peça mostra o local numa etiqueta azul ao lado da quantidade.
- **Imprimir checklist:** coluna Local e peças em ordem de corredor (A-01, A-02, B-01...); peças sem local vão para o fim — o separador passa uma vez só por cada prateleira.
- Testado numa cópia na porta 3999 (catálogo, estoque, card e impressão).
- Os locais ainda precisam ser cadastrados pelo usuário no Catálogo (hoje nenhum item tem local).

**Pendências que dependem do usuário:** escolher o layout A ou B da nova tela de Pedidos; etiqueta do pedido em rolo ou A4.
**Próximo:** item 7 (produtividade: tempo por pedido, itens por pessoa, gráficos).

## Sessão de 13/11/2026

**Item 7 — Produtividade** (pedido do usuário: "roda o item 7"; a sessão de 12/11 caiu por erro de conexão no meio):
- Aba nova **Produtividade** no menu (depois do Painel). Usa o carimbo que o checklist já grava em cada item (`item.por` = quem marcou, `item.em` = quando). Não precisa de campo novo.
- Período: 7 dias / 30 dias / 90 dias / 12 meses / Tudo (lembrado no aparelho, `volux_prod_periodo`).
- Indicadores: itens separados, pedidos separados (média de itens), **tempo médio por pedido** (e a mediana: "metade leva até…") e separadores.
- Gráficos: itens separados por dia/semana/mês, **itens por pessoa** (pedidos, dias com separação, itens/dia; clicar filtra a tela toda por aquela pessoa) e itens por **hora do dia** (mostra o horário de pico).
- Tabela **Tempo por pedido**: do 1º ao último item marcado, com início, fim, duração e quem separou (os 50 mais recentes). Entram os pedidos do Histórico e os que estão 100% prontos.
- Testado numa cópia na porta 3999 com 50 pedidos de exemplo (filtro por pessoa, troca de período, sem erros no console).
- Atenção: só conta itens marcados depois que o carimbo existe. Pedidos antigos sem `item.em` não aparecem. O tempo de um pedido que ficou parado de um dia para o outro inclui a noite.

**Próximo:** pendências do usuário: layout A/B/C da tela de Pedidos, etiqueta em rolo ou A4, cadastrar os locais das peças e copiar `data.json`/`users.json` do PC antigo.
- **Senha do admin neste PC:** a senha criada em 11/11 se perdeu. O `users.json` antigo foi guardado como `users.json.bak-2026-11-13` (fica fora do Git) e o Volux criou um `admin` novo. O usuário entrou e funcionou. Falta trocar a senha em "Usuários" e cadastrar os funcionários.
- **Total de cada máquina somando os pedidos** (pedido do usuário: "tenho uma cilíndrica num pedido, outra num outro e outra num outro… no total quero três cilíndricas para separar"): quadro **Máquinas para separar · todos os pedidos abertos** no topo da tela de Pedidos, abaixo dos indicadores. Cada máquina mostra o total, quantas faltam, quantas estão prontas e em quantos pedidos está; clicar filtra a lista só com os pedidos daquela máquina (clicar de novo volta). Atualiza na hora ao marcar itens. Funções `totaisMaquinas()` / `totalMaquinasHTML()` / `maqFiltro`. (Uma primeira versão com o total dentro de cada pedido foi desfeita: não era isso.)
- **Quadro de máquinas ligado ao Estoque** (pedido do usuário: "é exatamente isso, quero que vincule com o que temos no estoque"; protótipo aprovado: https://claude.ai/artifact/H61teG4YatPiK9HkrkQay9): cada máquina do quadro procura o item do Estoque pelo código/descrição (igual à baixa do pedido) ou pela descrição sem acentos. Mostra "estoque 5 · dá para separar" (verde), "estoque 2 · faltam 1 no estoque" (vermelho, com borda vermelha) ou "sem cadastro no estoque · cadastrar" (abre o cadastro do Estoque já com o nome da máquina). No topo: "N máquinas sem estoque suficiente". Compara com as máquinas que ainda faltam separar. Neste PC o Estoque está vazio, então as máquinas precisam ser cadastradas lá com o mesmo nome.

**Banco de dados MariaDB/MySQL (XAMPP)** (pedido do usuário, com print do phpMyAdmin: "quero vincular os dados nesse banco de dados"):
- Novo `db.js` (pacote `mysql2`). Ao ligar, o Volux cria o banco **`volux`** no MySQL do XAMPP (127.0.0.1:3306, usuário root sem senha). Dá para mudar em `db-config.json` ou nas variáveis `VOLUX_DB_HOST/PORT/USER/PASS/NAME`.
- `volux_estado` guarda o documento completo do sistema e é de onde o Volux lê ao ligar. As tabelas `pedidos`, `pedido_maquinas`, `pedido_itens`, `estoque` e `estoque_movimentos` são refeitas a cada gravação, para consultar no phpMyAdmin (situação aberto/histórico, progresso, quem separou cada item e quando, etc.).
- Cada gravação vai para o banco (fila, uma por vez) **e** para o `data.json`, que continua como cópia de segurança. Se o MySQL estiver desligado, o Volux funciona só com o `data.json`. Ao religar com o banco, vale o mais novo (o `data.json` antigo vai para `backups/data-antes-do-banco-*.json`).
- Testado num banco `volux_teste` (já apagado): importou 5 pedidos, a entrada de estoque foi parar na tabela, e apagando o `data.json` o Volux recriou tudo a partir do banco.
- Limite: editar as tabelas direto no phpMyAdmin **não** muda o Volux (elas são uma cópia para leitura). Os usuários ficam na tabela `usuarios` (ver abaixo).
- O MySQL do XAMPP precisa estar ligado **antes** de abrir o Volux.
- **Usuários no banco** (pedido do usuário: "pode colocar as senhas no banco de dados"): tabela `usuarios` (id, nome, usuario, senha_hash, senha_salt, admin, atualizado_em). A senha nunca é gravada, só o hash scrypt com salt. O `users.json` continua como cópia; vale o mais novo entre o banco e o arquivo. O admin só é criado sozinho se não existir nenhum usuário (nem no banco, nem no arquivo). Testado: apagando o `users.json`, os logins continuaram funcionando pelo banco e a senha errada foi recusada.
- **Revisão do dia** (pedido do usuário: "faça revisão de tudo"). Corrigido:
  - Cadastrar uma máquina no Estoque pelo quadro da tela de Pedidos trocava a tela para a lista do Estoque. Agora continua na tela de Pedidos.
  - "Forno" era ligado ao item "Armário do Forno" do Estoque (busca por "contém"). Agora o nome tem que ser igual, sem contar acentos e maiúsculas.
  - Banco: o documento principal (`volux_estado`) é gravado antes e separado das tabelas de consulta. Um erro nelas não trava mais a gravação nem fica repetindo. Observações longas foram limitadas para caber na coluna.
  - Usuários: a comparação banco × users.json não depende mais da ordem. Antes, cada vez que o Volux ligava, criava uma cópia à toa.
  - `db-config.json` (pode ter senha do banco) fora do Git.
- **Pendente (decisão do usuário):** a máquina em si não sai do Estoque quando o pedido é concluído. A baixa só desconta as peças do checklist. Então a quantidade de máquinas no Estoque precisa ser baixada à mão, ou dá para fazer a baixa automática.

## Sessão de 17/11/2026

**Mapa de vendas no mundo** (pedido do usuário: "quero um mapa-múndi onde conseguimos selecionar os países e ver o lugar exato onde a máquina está", e depois "uma barra de pesquisa para pesquisar por nome ou pelo código"). Protótipo aprovado: https://claude.ai/artifact/V6g8qVdMFre2LLbtyh52R9 (mapa-múndi + pesquisa). Os protótipos anteriores, de relatório por país/região (https://claude.ai/artifact/6QDcGBTib4xdUeYVun3UvJ) e de cadastro com País/Estado/Cidade (https://claude.ai/artifact/3yK1xiHyJn44haXm4ktyCn), ficaram como referência.
- Aba **Mapa** refeita: mapa (Leaflet/OpenStreetMap, zoom até a rua) + painel à direita com **Mundo › País › Estado › Cidade › pedido/máquina**. Cada nível mostra quantas máquinas foram vendidas ali e quais. Clicar entra no lugar e o mapa aproxima. A trilha no topo volta de nível.
- **Pesquisa** por nome da máquina ou **nº de série** (também cliente e nº do pedido), no mundo todo. O mapa fica só com os pinos encontrados e a parte que bateu aparece destacada. Enter abre a ficha quando só uma máquina é encontrada.
- **Ficha da máquina**: nº de série, cliente, pedido, situação/data, local, endereço e coordenadas.
- Filtros: produto, situação, **ano** e **mês** (data de conclusão; para pedidos em separação, a data de criação).
- **País/estado/cidade de cada pedido** (`p.lugar`): o Nominatim devolve o endereço completo (`addressdetails=1`). Para pedidos que já tinham local, busca pelo ponto (reverse). Enquanto não tem, lê do destino escrito. Pedidos fora do Brasil agora são localizados no país certo (antes a busca era só no Brasil). Pedidos sem endereço reconhecido aparecem em "Sem local definido".
- Testado numa cópia com pedidos na Bahia, no Panamá e no Paraguai: todos localizados. O caminho Brasil › Bahia › cidades e a pesquisa "gt26" (2 máquinas em 2 países, ficha com zoom no local) funcionaram, sem erros no console.
- Diferença do protótipo: os países não ficam coloridos pela quantidade vendida (mapa de ruas do OpenStreetMap). A quantidade aparece no painel.
- Pendente: campo País/Estado/Cidade no cadastro do pedido (protótipo feito, não aprovado) e envio deste commit para o GitHub (precisa do pedido do usuário).

## Sessão de 18/11/2026
- **Atalho "Volux" na Área de Trabalho** (pedido do usuário: "um atalho para subir o site"): abre o `Volux.vbs`, que agora também liga o **MySQL do XAMPP** se estiver desligado (`mysqld --standalone`, escondido; espera até 15 s respondendo ao `mysqladmin ping`). Depois liga o servidor do Volux e abre o sistema numa janela própria (Edge/Chrome em modo app). Se o MySQL não ligar, avisa e abre mesmo assim, salvando só no `data.json`. Testado: com o servidor desligado e o MySQL ligado, o atalho subiu o Volux (porta 3000 respondendo).
- **Logo do Volux na janela e na barra de tarefas** (pedido do usuário: "a logo dele está pelo navegador, quero que fique tudo a logo dele"): o `Volux.vbs` procura no Menu Iniciar o atalho do Volux **instalado como aplicativo** (Edge: "Instalar este site como aplicativo", que cria um atalho com `--app-id`) e abre por ele. Sem o app instalado, abre como antes (`--app=URL`, com o ícone do navegador). O `manifest.webmanifest` já tem nome, ícones e `display: standalone`. Botão **"Instalar aplicativo"** no cabeçalho do Volux (aparece quando o navegador permite instalar; testado no Chrome: aparece). **Falta o usuário clicar nele e confirmar "Instalar"** (a confirmação é uma janela do navegador que eu não consigo clicar).
- **Mapa-múndi do protótipo no Volux** (pedido do usuário: "sobe o mapa do protótipo para o Volux"): a aba Mapa trocou o mapa de ruas (Leaflet) pelo **mapa-múndi do protótipo** (jsVectorMap 1.5.3, instalado pelo npm e servido pelo próprio Volux em `/vendor/jsvectormap`, sem depender de site externo). Países coloridos pela quantidade vendida (azul claro → escuro), **um pino laranja por máquina** no endereço do cliente, clicar no país/pino entra no lugar, rodinha do mouse ou +/− aproximam. O painel (Mundo › País › Estado › Cidade, pesquisa e ficha) continua igual. A ficha ganhou o link "Ver a rua no mapa", que abre o OpenStreetMap no ponto exato. O Leaflet continua no Roteiro e nos mapinhas do cadastro.
- Testado numa cópia: mapa com 176 países e 12 pinos, Brasil › Bahia, pesquisa "gt26" (2 pinos) e ficha com link, sem erros. Não deu para ver a imagem (o print do Chrome trava em aba local).
- **Atalho**: o app instalado no Edge (`--app-id=pkbcmfiehbbihapdjlhemgbpopaeojpc`) foi encontrado e o atalho "Volux" abre por ele (janela "Volux" com o logo). O Edge também criou "Volux (1)" na Área de Trabalho e um atalho de **iniciar com o Windows** (pasta Inicializar), que abre o app sem ligar servidor/banco.

## Sessão de 08/12/2026

**Revisão de segurança ("acesse como se fosse um hacker") + correções** (pedido do usuário: "acesse como se fosse um raker invadindo meu sistema" e depois "pode resolver"). Fiz o papel de atacante lendo `server.js`, `db.js` e as telas. Resultado: o sistema está bem feito — senhas só em hash scrypt+salt com `timingSafeEqual`, login com trava de 5 erros/15 min por IP, SQL parametrizado, XSS quase todo coberto por `esc()`, sem CSRF (usa cabeçalho `x-volux-token`, não cookie), backup-download só para admin, operador não cria usuário nem vira admin.
- **Corrigido agora (seguro, sem quebrar o acesso pelo celular):**
  - Limite do corpo das requisições de 10 MB → **2 MB** (um funcionário logado mandando um JSON gigante deixava o servidor lento). Testado: payload de 3 MB agora é recusado com 413.
  - **Cabeçalhos de segurança** em todas as respostas: `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN` (não dá para abrir o Volux dentro de iframe de outro site) e `Referrer-Policy: same-origin`.
  - XSS cosmético: o alerta "Faltando X itens" (linha ~3304) agora passa o nome pelo `esc()`.
  - Testado numa cópia na porta 3999 (conectou no banco, cabeçalhos presentes, 413 no payload grande, sem erros).
- **Deixado como está, de propósito:** `GET /api/network-info` continua sem login porque a página `rede.html` (QR do celular) depende dela, e o que vaza é só o IP interno.
- **Furo principal que ainda falta decidir (depende do usuário):** o servidor sobe em `0.0.0.0` só em **HTTP**. Qualquer aparelho na mesma rede alcança o Volux e, sem HTTPS, dá para farejar senha/token no login. Opções: HTTPS com certificado local (aviso no celular), ou manter só se a rede for de confiança.
- **MySQL root sem senha:** fica local (XAMPP), mas o ideal é pôr senha em `db-config.json`. Não fiz no automático para não travar o XAMPP que está rodando.

**Próximo:** decisão do usuário sobre HTTPS e senha do MySQL; pendências antigas (layout A/B/C da tela de Pedidos, etiqueta rolo/A4, cadastrar locais e estoque, trazer data.json/users.json do PC antigo, enviar commits ao GitHub).

**HTTPS (continuação da revisão de segurança)** (pedido do usuário: "segue com o HTTPS"):
- Gerado um certificado próprio em `certs/` (OpenSSL; `cert.pem` + `key.pem`, validade 10 anos, SAN para localhost, 127.0.0.1 e 192.168.1.113). A pasta `certs/` ficou no `.gitignore` (a chave privada não vai para o GitHub).
- `server.js`: além do HTTP na 3000 (atalhos, QR e app instalado seguem iguais), o Volux agora sobe **HTTPS em paralelo na 3443** (`HTTPS_PORT`, = PORT+443) quando o certificado existe. Sem certificado, roda só em HTTP como antes — nada quebra. O console mostra a linha "Seguro: https://IP:3443".
- É por essa URL https que a senha vai protegida na rede. Como o certificado é próprio, o navegador/celular mostra um aviso na primeira vez ("não seguro" / "avançar mesmo assim") — é normal, basta aceitar uma vez.
- Testado numa cópia (portas 3998/3999): HTTP e HTTPS respondem, a tela de login abre pelo https (200) e o /api/login responde pelo https. Sem erros.
- Pendente: se o IP da rede mudar (DHCP), o aviso do certificado continua, mas funciona; para tirar o aviso de vez seria preciso instalar o certificado no celular. Fazer o atalho/QR do celular apontarem para o https, se o usuário quiser usar sempre o seguro.

**Certificado confiável para o Android** (pedido do usuário: "gera o certificado confiável pro android"):
- Criada uma **autoridade certificadora própria** (`certs/ca-cert.pem` + `ca-key.pem`, "Volux Root CA", 10 anos) e um **certificado do servidor assinado por ela** (`certs/cert.pem` = cadeia leaf+CA, `key.pem`), com SAN para localhost, 127.0.0.1 e **192.168.1.113** e EKU serverAuth. Tudo em `certs/` (fora do Git).
- O `server.js` já lê `certs/cert.pem`+`key.pem`, então o HTTPS da 3443 agora apresenta o certificado assinado pela CA. Validado com `openssl s_client` → "Verify return code: 0 (ok)".
- A CA foi copiada para a Área de Trabalho como **`Volux-CA-android.crt`** para instalar no celular.
- No Android: instalar essa CA (Ajustes › Segurança › Criptografia e credenciais › Instalar certificado › Certificado CA). Depois `https://192.168.1.113:3443` abre sem aviso e o Chrome oferece "Instalar aplicativo" (tela cheia, logo, câmera).
- Limite: o certificado vale para o IP 192.168.1.113. Se o IP do PC mudar (DHCP), o aviso volta — vale fixar o IP do PC no roteador. Para trocar o IP do certificado, é só regerar com o novo IP.

**Ajustes de layout no celular (mobile)** (pedido do usuário: "está muito desproporcional... faça os ajustes para o mobile"):
- Bloco de CSS mobile novo (`@media max-width:600px` e `380px`) em `separacao-pedidos_1.html`:
  - Header mais baixo e sem sobreposição: logo menor, "Pedidos"/divisor escondidos, botão Sair vira só ícone, "Instalar aplicativo" escondido no celular.
  - Abas menores; `main` com menos padding.
  - Barra de busca ocupa a linha toda; Câmera e Imprimir dividem a linha de baixo.
  - Indicadores (ped-stats) compactos em 2 colunas (número 26px em vez de 34px).
  - Quadro "Máquinas para separar" em 1 coluna.
  - Cartão do pedido: nome do cliente 18px, barra/progresso menores, a faixa de informações (destino/endereço/responsável/prazo) empilha verticalmente.
- Protótipos atualizados para conferência no celular: tela cheia (McSBtyeLeA1teBPrxUZgvg) e moldura de celular (496NCWW1jomnJJ85piPo5d).

## Sessão de 22/12/2026
- **GitHub:** enviados os 3 commits de mobile (pedido do usuário: "o celular já pode subir").
- **data.json/users.json do PC antigo:** este PC já tem a cópia do pendrive até 21/10/2026 (3 pedidos e 488 produtos iguais). Só falta o que tiver sido lançado no PC antigo depois de 21/10, se tiver. O usuário vai ver se consegue acesso.
- **Servidor:** estava desligado, junto com o MySQL. Os dois foram ligados. O IP do PC agora é **192.168.1.109** (o certificado do Android é do .113, então o https mostra aviso de novo; fixar o IP no roteador ou regerar o certificado).
- **Senha:** a senha do usuário `Vitor` foi trocada por uma provisória (passada no chat). Backup em `backups/users-antes-reset-senha-2026-12-22.json`. Falta o usuário trocar em "Usuários".
- **Roteiro travado** (pedido do usuário: "na hora de traçar as rotas não tá abrindo"): o `Referrer-Policy: same-origin` da revisão de segurança (08/12) tirava o Referer, e o servidor de mapas do OpenStreetMap passou a responder 403 "Access blocked". Voltou para `strict-origin-when-cross-origin` (manda só a origem). Os tiles agora são de `tile.openstreetmap.org`, sem os subdomínios a/b/c. A `fmtDuracao` do Roteiro era sobrescrita pela da Produtividade e mostrava "3 min" para 3.671 km: virou `fmtTempoRota`. Testado: a rota traçou em 5 s com 3 entregas, 3.671 km, 50h05.
- **Volumes e peso bruto do pedido** (pedido do usuário: "na hora que finalizar o pedido, ele já passa a quantidade de volume e todo o peso"):
  - Catálogo › Peso & Medidas: coluna nova **Volume próprio** (`catalogoItens[nome].volumeProprio`). Marcar na máquina (ex.: "Gerador de Curvas CNC TLJR", "Forno"). Cada um conta como 1 volume, com o peso já embalado.
  - Caixas & Pallets: campo **Peso vazia (kg)** (`tara`), que entra no peso bruto.
  - Cálculo (`calcularEmbalagemPedido`): as peças vão para as caixas. Ao abrir uma caixa, escolhe a menor que leve tudo o que falta (antes abria uma caixinha por peça) e confere as medidas, não só o volume. Os acessórios do kit da máquina não contam. Volumes = itens de volume próprio + caixas + pallets + itens sem caixa.
  - Etiqueta de Carregamento ("Pedido pronto"): volumes e **peso bruto** já vêm calculados e dá para corrigir; avisa quando falta peso. Salva `p.volumes`/`p.pesoBruto`, e o peso sai no rodapé da etiqueta.
  - Ao "Mover p/ Histórico", se ninguém preencheu, guarda o calculado. O Histórico mostra volumes e peso. Coluna `peso_bruto` na tabela `pedidos` do MySQL.
  - Testado numa cópia (porta 3999, banco `volux_teste`, já apagado): TLJR com 48,5 kg + 1 caixa de peças = 2 volumes, 67,2 kg bruto, gravado no banco.
- **Próximo:** o usuário vai passar os pesos e medidas (peças, caixas e máquinas) para cadastrar no Catálogo.
- **Botão Atualizar** (pedido do usuário: "faça um botão dentro do sistema para ir atualizando"): botão "Atualizar" no cabeçalho (no celular aparece só o ícone). Ele recarrega o Volux e continua na mesma aba e logado. Rota nova `GET /api/versao` (sem login), que muda quando um arquivo de `public/` muda ou o servidor é religado. A tela confere a cada 1 min e quando a janela volta ao foco. Se tiver versão nova e ninguém estiver mexendo, atualiza sozinha. Se tiver janela aberta ou alguém digitando, o botão fica azul piscando: "Nova versão · Atualizar". Motivo: o recarregamento automático antigo (`/api/rev`) precisa de login e parava quando o servidor era religado (sessão expirada). Por isso a janela do usuário ficou com o Roteiro antigo ("Access blocked"). Testado: o aviso acende com janela aberta, atualiza sozinho sem janela aberta e o clique recarrega na mesma aba.
- **Etiqueta de envio 10 × 15 cm** (pedido do usuário: integrar o modelo `etiqueta-envio.html` e "para quando for imprimir as etiquetas, vai sair desse jeito"): `htmlCarregamento` trocou o modelo A4 antigo (do Canva, com os óculos) por este. Continua no mesmo botão "Etiqueta de Carregamento" e na janela "Pedido pronto". Sai uma etiqueta por volume (1/n).
  - Remetente fixo (`REMETENTE`: Tooling Equipamentos Óticos, Antonio Jose da Silva 1080, Paranavaí/PR, (44) 3422-1900, CNPJ 00.235.167/0001-31). Se existir `public/logo-remetente.png`, o logo entra no topo; sem o arquivo, sai só o nome.
  - Destinatário vem do pedido: nome (sem o "Cliente:" na frente), endereço, bairro, cidade/UF (do `p.lugar` ou do destino), telefone. Também vêm o nº do pedido, a NF, a data de hoje e o peso bruto (no rodapé).
  - **CEP** com código de barras. Se o campo CEP e o CEP escrito no destino forem diferentes, vale o que é do estado do destino (`FAIXAS_CEP_UF`), e a janela avisa. Ex.: o pedido 29069 tinha 87708-010 (Paranavaí) no campo e sai com 59610-210 (Mossoró). Também avisa CEP fora do estado, sem CEP ou sem endereço.
  - **Avisos de manuseio como opção** (pedido do usuário: "coloca como se fosse uma opção, onde posso tirar e colocar"): Frágil, Este lado para cima, Proteger da umidade e Não empilhar, para marcar na janela. Ficam salvos no pedido (`p.avisosManuseio`). Pedido novo começa com os últimos usados no aparelho.
  - Testado: a janela mostra as opções e o aviso de CEP, e a etiqueta de 2 volumes saiu igual ao modelo.
- **Uma etiqueta só: a de envio** (pedido do usuário, com print: "ainda está saindo essa etiqueta, arruma"). O botão "Etiqueta do Pedido" ainda imprimia a etiqueta pequena de separação (100×50 com QR). Agora:
  - No cartão ficou só o botão **"Etiqueta de Envio"**, sempre visível, que abre a janela de volumes/NF/avisos. O botão "Etiqueta de Carregamento" (que só aparecia com 100%) saiu. No Histórico o botão também mudou de nome.
  - `imprimirEtiquetaPedido` agora abre essa janela. Isso vale para a opção "Abrir a etiqueta de envio ao salvar" do novo pedido e para o botão da tela do código de barras. A etiqueta pequena antiga (`htmlEtiquetaPedido`) foi apagada.
  - O **QR do pedido** foi para a etiqueta de envio, ao lado do destinatário ("Abrir no Volux").
  - **Papel**: "Folha A4 (impressora comum)" ou "Etiqueta 10 × 15 cm (térmica)", lembrado no aparelho (`volux_etq_papel`). O padrão é A4, porque a impressora do usuário é uma HP Smart Tank 580. No A4 sai uma etiqueta por folha, no alto, com borda para recortar.
- **Logo na etiqueta de envio** (pedido do usuário: "faltou nossa logo", mandou a imagem): `public/logo-remetente.png` (copiado de `Downloads/images.png`, o desenho verde, parecido com o `logo.png` antigo). A etiqueta já procurava esse arquivo, então aparece no topo, ao lado de "TOOLING EQUIPAMENTOS ÓTICOS". Testado.
