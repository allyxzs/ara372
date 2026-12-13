# main.g — interface de linha de comando do ARA 372.
#
# Linguagem principal: GAP.
#
# O lançador bin/ara372 chama o GAP com este arquivo e passa os
# argumentos na variável de ambiente ARA372_ARGS (o GAP não entrega
# argv de forma portável para scripts). Toda a matemática está em
# src/grupos.g; aqui só formatamos a saída: texto, SVG, HTML e JSON.
#
# Códigos de saída: 0 ok · 1 comando desconhecido ·
# 2 parâmetro inválido · 3 rota de API desconhecida.

Read("src/grupos.g");

# O GAP quebra linhas de Print em 80 colunas por padrão, o que
# partiria o SVG/HTML/JSON gerados. Alargamos a "tela" virtual.
SizeScreen([10000, 24]);

Slogan := "Colecionando simetrias, selo a selo";

Argumentos := function()
    local bruto;
    if not IsBound(GAPInfo.SystemEnvironment.ARA372_ARGS) then
        return [];
    fi;
    bruto := GAPInfo.SystemEnvironment.ARA372_ARGS;
    if bruto = "" then
        return [];
    fi;
    return SplitString(bruto, " ");
end;

# ------------------------------------------------------------------
# demo: a página de apresentação do álbum (~15 s de GIF)
# ------------------------------------------------------------------

ComandoDemo := function()
    local s4, a5, d8, psl, sl, sylS4, sylA5, acao, b2, b3, sinal;
    s4 := Ficha(BuscaSelo("s4"));
    a5 := Ficha(BuscaSelo("a5"));
    d8 := Ficha(BuscaSelo("d8"));
    psl := Ficha(BuscaSelo("psl25"));
    sl := Ficha(BuscaSelo("sl25"));
    sylS4 := InfoSylow(SymmetricGroup(4));
    sylA5 := InfoSylow(AlternatingGroup(5));
    acao := AcaoS4();
    b2 := BurnsideQuadrado(2);
    b3 := BurnsideQuadrado(3);
    sinal := SinalS4();

    Print("ARA 372 — Teoria computacional de grupos em GAP\n");
    Print(Slogan, "\n\n");

    Print("[1] O catálogo (ordens calculadas): ",
          Junta(List(Catalogo{[1..6]}, selo -> Concatenation(
              selo.nome, "=", String(Ficha(selo).ordem))), ", "),
          ",\n    ",
          Junta(List(Catalogo{[7..11]}, selo -> Concatenation(
              selo.nome, "=", String(Ficha(selo).ordem))), ", "),
          "\n\n");

    Print("[2] Equações de classes de conjugação:\n");
    Print("    S4: ", s4.ordem, " = ", SomaTexto(s4.tamanhosClasses),
          "  (5 classes)\n");
    Print("    A5: ", a5.ordem, " = ", SomaTexto(a5.tamanhosClasses),
          "  (5-ciclos: 12+12)\n\n");

    Print("[3] Subgrupos normais de S4 têm ordens ",
          ListaTexto(s4.normais), ":\n");
    Print("    1, V4, A4 e S4. Já A5 só tem ", ListaTexto(a5.normais),
          ": é simples,\n");
    Print("    o selo raro do álbum.\n\n");

    Print("[4] Sylow: em S4, n2=", sylS4[1].n, " (ordem ",
          sylS4[1].ordem, ") e n3=", sylS4[2].n, ";\n");
    Print("    em A5, n2=", sylA5[1].n, ", n3=", sylA5[2].n,
          " e n5=", sylA5[3].n, " — nenhum é 1,\n");
    Print("    logo nenhum Sylow de A5 é normal.\n\n");

    Print("[5] Centro e derivado: Z(D8) tem ordem ", d8.centro,
          "; S4' = A4 (", s4.derivado, "),\n");
    Print("    A5' = A5 (", a5.derivado, "): A5 é perfeito.\n");
    Print("    Sinal em S4: ", sinal.pares, " permutações pares, ",
          sinal.impares, " ímpares.\n\n");

    Print("[6] Órbita–estabilizador em S4: ", acao.ordem, " = ",
          Length(acao.orbitaPonto), " x ", acao.estabilizadorPonto,
          " (ação nos pontos)\n");
    Print("    e ", acao.ordem, " = ", acao.orbitaTransposicao, " x ",
          acao.centralizadorTransposicao,
          " (conjugação nas transposições).\n\n");

    Print("[7] Burnside no quadrado, a menos das 8 simetrias: ",
          b2.total, " desenhos\n");
    Print("    com 2 cores (", b2.soma, "/8)");
    Print(" e ", b3.total, " com 3 cores (", b3.soma, "/8).\n\n");

    Print("[8] PSL(2,5) tem ordem ", psl.ordem,
          " e é simples: é o A5 disfarçado\n");
    Print("    de matrizes. SL(2,5) tem ordem ", sl.ordem,
          " e centro ", sl.centro, ".\n\n");

    Print("Tudo isso é calculado pelo GAP, selo a selo.\n");
end;

# ------------------------------------------------------------------
# grupos: a ficha de catálogo inteira, um selo por bloco
# ------------------------------------------------------------------

ComandoGrupos := function()
    local selo, f;
    Print("Catálogo do ARA 372 — os selos da coleção\n\n");
    for selo in Catalogo do
        f := Ficha(selo);
        Print("cat. ", selo.catalogo, "  ", selo.nome, " — ",
              selo.titulo, "\n");
        Print("  ordem ", f.ordem, " · classes ",
              f.numeroClasses, " (", ListaTexto(f.tamanhosClasses),
              ") · centro ", f.centro, "\n");
        Print("  derivado ", f.derivado, " · normais ",
              ListaTexto(f.normais), " · expoente ", f.expoente,
              " · abeliano ", SimNao(f.abeliano),
              " · simples ", SimNao(f.simples), "\n");
    od;
end;

# ------------------------------------------------------------------
# classes <chave>: detalhe das classes de conjugação de um selo
# ------------------------------------------------------------------

ComandoClasses := function(chave)
    local selo, f, c;
    selo := BuscaSelo(chave);
    if selo = fail then
        Print("Erro: selo desconhecido \"", chave, "\". Chaves: ",
              Junta(ChavesCatalogo(), " "), "\n");
        QUIT_GAP(2);
    fi;
    f := Ficha(selo);
    Print("Classes de conjugação de ", selo.nome, " (", selo.titulo,
          "), ordem ", f.ordem, "\n\n");
    for c in f.classes do
        Print("  representante ", c.representante,
              " · tamanho ", c.tamanho,
              " · ordem do elemento ", c.ordem,
              " · centralizador ", c.centralizador, "\n");
    od;
    Print("\nEquação de classes: ", f.ordem, " = ",
          SomaTexto(f.tamanhosClasses), "\n");
    Print("Distribuição das ordens dos elementos: ",
          Junta(List(f.ordens,
                     par -> Concatenation(String(par[2]), " de ordem ",
                                          String(par[1]))), ", "),
          "\n");
end;

# ------------------------------------------------------------------
# normais: a escada de subgrupos normais dos selos principais
# ------------------------------------------------------------------

ComandoNormais := function()
    local chave, selo, f;
    Print("Subgrupos normais (ordens de todos eles)\n\n");
    for chave in ["s3", "s4", "s5", "a4", "a5", "d8", "c6", "q8",
                  "v4", "psl25", "sl25"] do
        selo := BuscaSelo(chave);
        f := Ficha(selo);
        Print("  ", selo.nome, " (ordem ", f.ordem, "): ",
              ListaTexto(f.normais), "\n");
    od;
    Print("\nEm S4 a escada é 1 < V4 < A4 < S4 (ordens 1, 4, 12, 24):\n");
    Print("o V4 das duplas transposições é normal porque conjugação\n");
    Print("preserva o tipo de ciclo. Em A5 a escada não tem degraus:\n");
    Print("só 1 e 60 — é a simplicidade de A5.\n");
end;

# ------------------------------------------------------------------
# sylow: os números n_p, contados conjugando de verdade
# ------------------------------------------------------------------

ComandoSylow := function()
    local chave, selo, info, item;
    Print("Subgrupos de Sylow: ordem e número de conjugados n_p\n");
    Print("(n_p contado conjugando o Sylow por todos os elementos)\n\n");
    for chave in ["a4", "s4", "a5", "s5"] do
        selo := BuscaSelo(chave);
        info := InfoSylow(selo.grupo);
        Print("  ", selo.nome, " (ordem ", Size(selo.grupo), "): ",
              Junta(List(info, item -> Concatenation(
                  "n", String(item.p), "=", String(item.n),
                  " (ordem ", String(item.ordem), ")")), " · "),
              "\n");
    od;
    Print("\nConfira o teorema: n_p é congruente a 1 módulo p e\n");
    Print("divide o índice. Em A5, n5=6: são os 6 subgrupos de ordem 5\n");
    Print("gerados pelos 24 elementos de ordem 5 (24/4 = 6).\n");
end;

# ------------------------------------------------------------------
# acao: órbita–estabilizador nos dois exemplos clássicos
# ------------------------------------------------------------------

ComandoAcao := function()
    local acao, d8orbita, d8estab;
    acao := AcaoS4();
    d8orbita := Orbit(Quadrado, 1);
    d8estab := Size(Stabilizer(Quadrado, 1));
    Print("Ações de grupo e o teorema órbita–estabilizador\n\n");
    Print("S4 agindo em {1,2,3,4}: a órbita de 1 é ",
          ListaTexto(acao.orbitaPonto), " (tamanho ",
          Length(acao.orbitaPonto), ")\n");
    Print("e o estabilizador de 1 tem ordem ",
          acao.estabilizadorPonto, " (é um S3): ",
          acao.ordem, " = ", Length(acao.orbitaPonto), " x ",
          acao.estabilizadorPonto, ".\n\n");
    Print("S4 agindo por conjugação: a órbita da transposição (1,2)\n");
    Print("tem ", acao.orbitaTransposicao,
          " elementos (todas as transposições) e o\n");
    Print("estabilizador é o centralizador, de ordem ",
          acao.centralizadorTransposicao, ": ", acao.ordem, " = ",
          acao.orbitaTransposicao, " x ",
          acao.centralizadorTransposicao, ".\n\n");
    Print("D8 agindo nos vértices do quadrado: órbita de 1 com ",
          Length(d8orbita), " vértices,\n");
    Print("estabilizador de ordem ", d8estab,
          " (a reflexão pela diagonal): 8 = ",
          Length(d8orbita), " x ", d8estab, ".\n");
end;

# ------------------------------------------------------------------
# burnside: colorir o quadrado contando órbitas
# ------------------------------------------------------------------

ComandoBurnside := function()
    local cores, b;
    Print("Lema de Burnside: colorir os vértices do quadrado\n");
    Print("a menos das 8 simetrias de D8\n\n");
    for cores in [2, 3, 4] do
        b := BurnsideQuadrado(cores);
        Print("  ", cores, " cores: ciclos por simetria ",
              ListaTexto(b.ciclos), "\n");
        Print("    pontos fixos ", SomaTexto(b.fixas), " = ",
              b.soma, "; órbitas = ", b.soma, "/8 = ", b.total, "\n");
    od;
    Print("\nSem Burnside seriam 2^4 = 16 coloridas com 2 cores;\n");
    Print("identificando as simétricas sobram 6 desenhos de verdade.\n");
end;

# ------------------------------------------------------------------
# cayley: a tabela de multiplicação de S3
# ------------------------------------------------------------------

ComandoCayley := function()
    local c, i, j, linha;
    c := CayleyS3();
    Print("Tabela de Cayley de S3, com a = (1,2,3) e b = (1,2)\n");
    Print("elementos: ", Junta(List([1..6], i -> Concatenation(
        c.rotulos[i], "=", c.elementos[i])), "  "), "\n\n");
    Print("       ", Junta(List(c.rotulos,
        r -> String(r, 5)), ""), "\n");
    for i in [1..6] do
        linha := Concatenation("  ", String(c.rotulos[i], 4), " ");
        for j in [1..6] do
            Append(linha, String(c.tabela[i][j], 5));
        od;
        Print(linha, "\n");
    od;
    Print("\nA tabela não é simétrica em relação à diagonal:\n");
    Print("ab e ba são elementos diferentes — S3 não é abeliano.\n");
    Print("Note ba = a²b, a relação que define o grupo diedral.\n");
end;

# ------------------------------------------------------------------
# simples: a simplicidade de A5 (e o disfarce PSL(2,5))
# ------------------------------------------------------------------

ComandoSimples := function()
    local a5, psl, sl, subs, tamanhos;
    a5 := Ficha(BuscaSelo("a5"));
    psl := Ficha(BuscaSelo("psl25"));
    sl := Ficha(BuscaSelo("sl25"));
    subs := SubgruposPorPares(AlternatingGroup(5));
    tamanhos := Collected(List(subs, Length));
    Print("A5 é simples: os únicos subgrupos normais têm ordens ",
          ListaTexto(a5.normais), ".\n\n");
    Print("Enumerando os subgrupos de A5 por pares de geradores\n");
    Print("(60 x 60 pares, deduplicando os conjuntos) achamos ",
          Length(subs), " subgrupos:\n");
    Print("  ", Junta(List(tamanhos, par -> Concatenation(
        String(par[2]), " de ordem ", String(par[1]))), ", "), "\n");
    Print("Nenhum deles, fora 1 e o próprio A5, é normal — se fosse,\n");
    Print("seria uma união de classes de conjugação, e nenhuma soma\n");
    Print("parcial de 1 + 12 + 12 + 15 + 20 divide 60 além de 1 e 60.\n\n");
    Print("PSL(2,5) também tem ordem ", psl.ordem, ", normais ",
          ListaTexto(psl.normais), " e é simples: ", SimNao(psl.simples),
          ".\n");
    Print("É o mesmo selo com outra gravura: PSL(2,5) é isomorfo a A5.\n");
    Print("SL(2,5) tem ordem ", sl.ordem, ", centro de ordem ",
          sl.centro, " e normais ", ListaTexto(sl.normais),
          ":\n");
    Print("passar ao quociente pelo centro {I, -I} devolve o PSL(2,5).\n");
end;

# ------------------------------------------------------------------
# pagina: a página do álbum em HTML (stdout)
# ------------------------------------------------------------------

PaginaHTML := function()
    local linhas, selo, f;
    linhas := [];
    Add(linhas, "<!DOCTYPE html>");
    Add(linhas, "<html lang=\"pt-BR\">");
    Add(linhas, "<head><meta charset=\"utf-8\">");
    Add(linhas, "<title>ARA 372 — Álbum de selos dos grupos</title>");
    Add(linhas, "<style>");
    Add(linhas, "body{background:#e9dfc9;color:#33302a;font-family:Georgia,serif;margin:0;padding:28px}");
    Add(linhas, ".pagina{max-width:920px;margin:0 auto;background:#f3ead8;border:1px solid #c9b896;padding:30px 36px}");
    Add(linhas, "h1{margin:0 0 4px;font-size:30px}");
    Add(linhas, ".slogan{font-style:italic;color:#6b6250;margin:0 0 20px}");
    Add(linhas, ".fileira{display:flex;flex-wrap:wrap;gap:18px}");
    Add(linhas, ".selo{background:#fdf8ec;border:2px dashed #c9b896;padding:12px;width:150px;text-align:center}");
    Add(linhas, ".selo .valor{font-size:34px;font-weight:bold}");
    Add(linhas, ".selo .nome{font-size:18px;font-weight:bold}");
    Add(linhas, ".selo .cat{font-size:11px;color:#6b6250;letter-spacing:1px}");
    Add(linhas, ".selo .detalhe{font-size:12px;color:#4a463c}");
    Add(linhas, "table{border-collapse:collapse;margin:18px 0;background:#fdf8ec}");
    Add(linhas, "td,th{border:1px solid #c9b896;padding:5px 10px;font-size:14px;text-align:left}");
    Add(linhas, "form{margin:16px 0} select,button{font-family:Georgia,serif;font-size:15px;padding:4px 8px}");
    Add(linhas, ".carimbo{display:inline-block;border:3px double #8c2f39;color:#8c2f39;padding:4px 14px;transform:rotate(-6deg);font-weight:bold;letter-spacing:2px}");
    Add(linhas, "</style></head><body><div class=\"pagina\">");
    Add(linhas, "<h1>ARA 372 — Teoria computacional de grupos em GAP</h1>");
    Add(linhas, Concatenation("<p class=\"slogan\">", Slogan,
                              " · álbum do colecionador</p>"));
    Add(linhas, "<div class=\"fileira\">");
    for selo in Catalogo do
        f := Ficha(selo);
        Add(linhas, Concatenation(
            "<div class=\"selo\"><div class=\"cat\">CAT. ",
            selo.catalogo, "</div>",
            "<div class=\"valor\" style=\"color:", selo.cor, "\">",
            String(f.ordem), "</div>",
            "<div class=\"nome\" style=\"color:", selo.cor, "\">",
            selo.nome, "</div>",
            "<div class=\"detalhe\">", selo.titulo, "<br>",
            String(f.numeroClasses), " classes · centro ",
            String(f.centro), "</div></div>"));
    od;
    Add(linhas, "</div>");
    Add(linhas, "<h2>Ficha do catálogo</h2>");
    Add(linhas, "<table><tr><th>cat.</th><th>grupo</th><th>ordem</th><th>classes</th><th>centro</th><th>derivado</th><th>normais</th><th>simples</th></tr>");
    for selo in Catalogo do
        f := Ficha(selo);
        Add(linhas, Concatenation(
            "<tr><td>", selo.catalogo, "</td><td>", selo.nome,
            "</td><td>", String(f.ordem), "</td><td>",
            ListaTexto(f.tamanhosClasses), "</td><td>",
            String(f.centro), "</td><td>", String(f.derivado),
            "</td><td>", ListaTexto(f.normais), "</td><td>",
            SimNao(f.simples), "</td></tr>"));
    od;
    Add(linhas, "</table>");
    Add(linhas, "<p>A equação de classes de S4 é 24 = 1 + 3 + 6 + 6 + 8 e a de A5 é 60 = 1 + 12 + 12 + 15 + 20: os 5-ciclos, uma classe só em S5, partem-se em duas classes de 12 em A5. É essa aritmética que proíbe subgrupo normal próprio em A5.</p>");
    Add(linhas, "<form action=\"/api/grupo\" method=\"get\"><label>Ficha JSON de um selo: <select name=\"nome\">");
    for selo in Catalogo do
        Add(linhas, Concatenation("<option value=\"", selo.chave,
                                  "\">", selo.nome, "</option>"));
    od;
    Add(linhas, "</select></label> <button type=\"submit\">consultar</button></form>");
    Add(linhas, "<p><span class=\"carimbo\">COLECIONADO</span></p>");
    Add(linhas, "<p>Servidor despachante em Python (só stdlib) em 127.0.0.1:3720; toda a matemática é calculada pelo GAP.</p>");
    Add(linhas, "</div></body></html>");
    return Junta(linhas, "\n");
end;

# ------------------------------------------------------------------
# api: JSON gerado pelo núcleo
# ------------------------------------------------------------------

JSONGrupo := function(selo)
    local f;
    f := Ficha(selo);
    return Concatenation(
        "{\"chave\":\"", selo.chave, "\",\"nome\":\"", selo.nome,
        "\",\"catalogo\":\"", selo.catalogo, "\",\"ordem\":",
        String(f.ordem), ",\"classes\":[",
        ListaTexto(f.tamanhosClasses), "],\"centro\":",
        String(f.centro), ",\"derivado\":", String(f.derivado),
        ",\"normais\":[", ListaTexto(f.normais), "],\"expoente\":",
        String(f.expoente), ",\"abeliano\":", BoolJSON(f.abeliano),
        ",\"simples\":", BoolJSON(f.simples), "}");
end;

ComandoApi := function(args)
    local nome, param, selo, f, info, b, cores;
    if Length(args) < 2 then
        Print("{\"erro\":\"informe a rota da API\"}\n");
        QUIT_GAP(3);
    fi;
    nome := args[2];
    param := "";
    if Length(args) >= 3 then
        param := args[3];
    fi;

    if nome = "resumo" then
        Print("{\"projeto\":\"ARA 372\",\"versao\":\"1.0.0\",",
              "\"porta\":3720,\"linguagem\":\"GAP\",",
              "\"slogan\":\"", Slogan, "\",\"selos\":",
              Length(Catalogo), ",\"chaves\":[",
              Junta(List(ChavesCatalogo(),
                         c -> Concatenation("\"", c, "\"")), ","),
              "]}\n");
    elif nome = "grupo" or nome = "classes" or nome = "sylow" then
        selo := BuscaSelo(param);
        if selo = fail then
            Print("{\"erro\":\"selo desconhecido: ", param,
                  "\",\"chaves\":[",
                  Junta(List(ChavesCatalogo(),
                             c -> Concatenation("\"", c, "\"")), ","),
                  "]}\n");
            QUIT_GAP(2);
        fi;
        if nome = "grupo" then
            Print(JSONGrupo(selo), "\n");
        elif nome = "classes" then
            f := Ficha(selo);
            Print("{\"nome\":\"", selo.nome, "\",\"ordem\":",
                  f.ordem, ",\"classes\":[",
                  Junta(List(f.classes, c -> Concatenation(
                      "{\"representante\":\"", c.representante,
                      "\",\"tamanho\":", String(c.tamanho),
                      ",\"centralizador\":",
                      String(c.centralizador), "}")), ","),
                  "],\"equacao\":\"", f.ordem, " = ",
                  SomaTexto(f.tamanhosClasses), "\"}\n");
        else
            info := InfoSylow(selo.grupo);
            Print("{\"nome\":\"", selo.nome, "\",\"ordem\":",
                  Size(selo.grupo), ",\"sylow\":[",
                  Junta(List(info, item -> Concatenation(
                      "{\"p\":", String(item.p), ",\"ordem\":",
                      String(item.ordem), ",\"n\":",
                      String(item.n), "}")), ","),
                  "]}\n");
        fi;
    elif nome = "burnside" then
        if param = "2" then
            cores := 2;
        elif param = "3" then
            cores := 3;
        elif param = "4" then
            cores := 4;
        else
            Print("{\"erro\":\"cores deve ser 2, 3 ou 4\"}\n");
            QUIT_GAP(2);
        fi;
        b := BurnsideQuadrado(cores);
        Print("{\"cores\":", cores, ",\"simetrias\":8,\"soma\":",
              b.soma, ",\"desenhos\":", b.total, "}\n");
    elif nome = "simples" then
        # tudo calculado: fichas dos três selos e a enumeração dos
        # subgrupos de A5 por pares de geradores
        Print("{\"a5\":", JSONGrupo(BuscaSelo("a5")),
              ",\"subgruposA5\":",
              Length(SubgruposPorPares(AlternatingGroup(5))),
              ",\"psl25\":", JSONGrupo(BuscaSelo("psl25")),
              ",\"sl25\":", JSONGrupo(BuscaSelo("sl25")), "}\n");
    else
        Print("{\"erro\":\"rota desconhecida: ", nome, "\"}\n");
        QUIT_GAP(3);
    fi;
end;

# ------------------------------------------------------------------
# ajuda e despacho
# ------------------------------------------------------------------

ComandoAjuda := function()
    Print("Uso: ara372 <comando>\n\n");
    Print("  --version        versão do agente\n");
    Print("  demo             a página de apresentação do álbum\n");
    Print("  grupos           ficha de todos os selos do catálogo\n");
    Print("  classes <chave>  classes de conjugação de um selo\n");
    Print("                   (chaves: ", Junta(ChavesCatalogo(), " "),
          ")\n");
    Print("  normais          ordens dos subgrupos normais\n");
    Print("  sylow            números de Sylow n_p, contados à mão\n");
    Print("  acao             órbita–estabilizador em exemplos\n");
    Print("  burnside         colorir o quadrado (lema de Burnside)\n");
    Print("  cayley           tabela de Cayley de S3\n");
    Print("  simples          a simplicidade de A5 e PSL(2,5)\n");
    Print("  grafico          página do álbum em SVG (stdout)\n");
    Print("  pagina           página do álbum em HTML (stdout)\n");
    Print("  api <rota> [parâmetro]  JSON: resumo, grupo, classes,\n");
    Print("                   sylow, burnside, simples\n");
    Print("  ajuda            esta ajuda\n\n");
    Print("Web: make serve  ->  http://127.0.0.1:3720/ (só localhost)\n");
end;

Despacha := function()
    local args, comando;
    args := Argumentos();
    if Length(args) = 0 then
        ComandoAjuda();
        QUIT_GAP(0);
    fi;
    comando := args[1];
    if comando = "--version" or comando = "versao" then
        Print("ARA 372 1.0.0\n");
    elif comando = "demo" then
        ComandoDemo();
    elif comando = "grupos" then
        ComandoGrupos();
    elif comando = "classes" then
        if Length(args) >= 2 then
            ComandoClasses(args[2]);
        else
            ComandoClasses("s4");
        fi;
    elif comando = "normais" then
        ComandoNormais();
    elif comando = "sylow" then
        ComandoSylow();
    elif comando = "acao" then
        ComandoAcao();
    elif comando = "burnside" then
        ComandoBurnside();
    elif comando = "cayley" then
        ComandoCayley();
    elif comando = "simples" then
        ComandoSimples();
    elif comando = "grafico" then
        Print(GraficoSVG(), "\n");
    elif comando = "pagina" then
        Print(PaginaHTML(), "\n");
    elif comando = "api" then
        ComandoApi(args);
    elif comando = "ajuda" or comando = "--help" or comando = "-h" then
        ComandoAjuda();
    else
        Print("Erro: comando desconhecido \"", comando, "\".\n");
        ComandoAjuda();
        QUIT_GAP(1);
    fi;
    QUIT_GAP(0);
end;

Despacha();
