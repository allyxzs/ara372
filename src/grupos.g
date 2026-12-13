# grupos.g — núcleo do ARA 372: teoria computacional de grupos.
#
# Linguagem principal: GAP.
#
# Tudo aqui é calculado de verdade pelo GAP (grupos de permutações,
# classes de conjugação, subgrupos normais, Sylow, ações, Burnside),
# sem pacotes opcionais: só a biblioteca central que vem com o
# `apt install gap`. Duas escolhas deliberadas por isso:
#
#   * nada de StructureDescription/IdGroup (pedem a biblioteca de
#     grupos pequenos, pacote separado) — os nomes do catálogo são
#     nossos, escritos à mão;
#   * nada de Normalizer/AllSubgroups em grupos grandes (pedem a
#     biblioteca de grupos transitivos) — o número de Sylow é contado
#     conjugando o subgrupo por todos os elementos e deduplicando,
#     e os subgrupos de A5 são enumerados por pares de geradores.
#
# A identidade do projeto é o álbum de selos: cada grupo é um selo
# do catálogo, com número de catálogo, valor facial (a ordem do
# grupo) e cor de tinta. Os textos de apresentação vivem em
# src/main.g; este arquivo só calcula.

# ------------------------------------------------------------------
# Utilidades de texto (o GAP não tem um "join" pronto para isto)
# ------------------------------------------------------------------

Junta := function(lista, separador)
    local resultado, i;
    resultado := "";
    for i in [1 .. Length(lista)] do
        if i > 1 then
            Append(resultado, separador);
        fi;
        Append(resultado, String(lista[i]));
    od;
    return resultado;
end;

# [1, 3, 6, 6, 8] -> "1, 3, 6, 6, 8"
ListaTexto := function(lista)
    return Junta(lista, ", ");
end;

# [1, 3, 6, 6, 8] -> "1 + 3 + 6 + 6 + 8" (equação de classes)
SomaTexto := function(lista)
    return Junta(lista, " + ");
end;

# true/false -> "sim"/"não"
SimNao := function(valor)
    if valor then
        return "sim";
    fi;
    return "não";
end;

# true/false -> "true"/"false" (JSON)
BoolJSON := function(valor)
    if valor then
        return "true";
    fi;
    return "false";
end;

# ------------------------------------------------------------------
# O catálogo: os selos da coleção
#
# D8 aqui é o grupo diedral de ORDEM 8 (simetrias do quadrado),
# a convenção do GAP (DihedralGroup(8)); quem escreve D4 para o
# mesmo grupo está contando os lados do quadrado. Registramos a
# ressalva no README para ninguém brigar com o álbum.
# ------------------------------------------------------------------

Catalogo := [
    rec(chave := "s3", nome := "S3", catalogo := "372.01",
        titulo := "simétrico de 3 letras", cor := "#a63d2f",
        grupo := SymmetricGroup(3)),
    rec(chave := "s4", nome := "S4", catalogo := "372.02",
        titulo := "simétrico de 4 letras", cor := "#274156",
        grupo := SymmetricGroup(4)),
    rec(chave := "s5", nome := "S5", catalogo := "372.03",
        titulo := "simétrico de 5 letras", cor := "#5b4a8a",
        grupo := SymmetricGroup(5)),
    rec(chave := "a4", nome := "A4", catalogo := "372.04",
        titulo := "alternado de 4 letras", cor := "#2e6e5e",
        grupo := AlternatingGroup(4)),
    rec(chave := "a5", nome := "A5", catalogo := "372.05",
        titulo := "alternado de 5 letras (o selo raro)", cor := "#b8860b",
        grupo := AlternatingGroup(5)),
    rec(chave := "d8", nome := "D8", catalogo := "372.06",
        titulo := "simetrias do quadrado (ordem 8)", cor := "#8a5a2b",
        grupo := DihedralGroup(8)),
    rec(chave := "c6", nome := "C6", catalogo := "372.07",
        titulo := "cíclico de ordem 6", cor := "#3f7a3a",
        grupo := CyclicGroup(6)),
    rec(chave := "q8", nome := "Q8", catalogo := "372.08",
        titulo := "quatérnios de Hamilton", cor := "#7a2e4d",
        grupo := QuaternionGroup(8)),
    rec(chave := "v4", nome := "V4", catalogo := "372.09",
        titulo := "quatro de Klein", cor := "#546e7a",
        grupo := Group((1,2)(3,4), (1,3)(2,4))),
    rec(chave := "psl25", nome := "PSL(2,5)", catalogo := "372.10",
        titulo := "projetivo especial linear sobre F5", cor := "#8c2f39",
        grupo := PSL(2, 5)),
    rec(chave := "sl25", nome := "SL(2,5)", catalogo := "372.11",
        titulo := "especial linear sobre F5", cor := "#44546a",
        grupo := SL(2, 5)),
];

BuscaSelo := function(chave)
    local selo;
    for selo in Catalogo do
        if selo.chave = chave then
            return selo;
        fi;
    od;
    return fail;
end;

ChavesCatalogo := function()
    return List(Catalogo, selo -> selo.chave);
end;

# ------------------------------------------------------------------
# Ficha de um grupo: tudo o que o álbum anota sobre o selo.
# Calculada uma vez por execução e guardada no próprio registro.
# ------------------------------------------------------------------

ClassesDetalhe := function(G)
    # Lista de registros (representante, tamanho, ordem do elemento,
    # tamanho do centralizador), ordenada por tamanho e depois pelo
    # representante, para a saída ser determinística.
    local classes, detalhe, c;
    classes := ConjugacyClasses(G);
    detalhe := [];
    for c in classes do
        Add(detalhe, rec(
            representante := String(Representative(c)),
            tamanho := Size(c),
            ordem := Order(Representative(c)),
            centralizador := Size(Centralizer(G, Representative(c)))));
    od;
    SortBy(detalhe, d -> [d.tamanho, d.representante]);
    return detalhe;
end;

TamanhosClasses := function(G)
    return SortedList(List(ConjugacyClasses(G), Size));
end;

TamanhosNormais := function(G)
    return SortedList(List(NormalSubgroups(G), Size));
end;

DistribuicaoOrdens := function(G)
    # [[ordem, quantos elementos], ...] ordenado pela ordem.
    return Collected(List(Elements(G), Order));
end;

Ficha := function(selo)
    local G;
    if IsBound(selo.ficha) then
        return selo.ficha;
    fi;
    G := selo.grupo;
    selo.ficha := rec(
        ordem := Size(G),
        classes := ClassesDetalhe(G),
        tamanhosClasses := TamanhosClasses(G),
        numeroClasses := Length(ConjugacyClasses(G)),
        centro := Size(Centre(G)),
        derivado := Size(DerivedSubgroup(G)),
        normais := TamanhosNormais(G),
        expoente := Exponent(G),
        abeliano := IsAbelian(G),
        simples := IsSimpleGroup(G),
        ordens := DistribuicaoOrdens(G));
    return selo.ficha;
end;

# ------------------------------------------------------------------
# Sylow: ordem do p-subgrupo e quantos conjugados ele tem.
#
# O número n_p é contado à mão: conjugamos P por cada elemento de G
# e deduplicamos os conjuntos de elementos. É o teorema de Sylow
# virando contagem — e dispensa Normalizer (pacote opcional).
# ------------------------------------------------------------------

ContaConjugados := function(G, P)
    local conjugados;
    conjugados := Set(List(Elements(G),
                           g -> SortedList(Elements(P ^ g))));
    return Length(conjugados);
end;

InfoSylow := function(G)
    # Para cada primo p que divide |G|: rec(p, ordem, n).
    local primos, resultado, p, P;
    primos := PrimeDivisors(Size(G));
    resultado := [];
    for p in primos do
        P := SylowSubgroup(G, p);
        Add(resultado, rec(p := p, ordem := Size(P),
                           n := ContaConjugados(G, P)));
    od;
    return resultado;
end;

# ------------------------------------------------------------------
# Subgrupos de A5 por pares de geradores (dispensa AllSubgroups
# em grupo grande): todo subgrupo de A5 é gerado por 2 elementos,
# então enumerar os 60 x 60 pares e deduplicar os conjuntos de
# elementos encontra todos os 59.
# ------------------------------------------------------------------

SubgruposPorPares := function(G)
    local subs, a, b;
    subs := Set([]);
    for a in Elements(G) do
        for b in Elements(G) do
            AddSet(subs, SortedList(Elements(Group(a, b))));
        od;
    od;
    return subs;
end;

# ------------------------------------------------------------------
# Ações: órbitas, estabilizadores e o lema de Burnside no quadrado
# ------------------------------------------------------------------

Quadrado := Group((1,2,3,4), (1,3));

# Número de ciclos (incluindo pontos fixos) de g agindo nos
# vértices {1,2,3,4}: é o expoente que entra em cores^ciclos.
CiclosNosVertices := function(g)
    return Length(Cycles(g, [1, 2, 3, 4]));
end;

# Lema de Burnside: colorir os vértices do quadrado com `cores`
# cores, a menos das 8 simetrias. Devolve rec(soma, total, porCiclo)
# com a conta aberta: quantos elementos têm k ciclos e cores^k.
BurnsideQuadrado := function(cores)
    local soma, porCiclo, g, k;
    soma := 0;
    porCiclo := [];
    for g in Elements(Quadrado) do
        k := CiclosNosVertices(g);
        soma := soma + cores ^ k;
        Add(porCiclo, k);
    od;
    return rec(soma := soma,
               total := soma / Size(Quadrado),
               ciclos := SortedList(porCiclo),
               fixas := List(SortedList(porCiclo), k -> cores ^ k));
end;

# Ação natural de S4 em {1,2,3,4} e ação por conjugação nas
# transposições: os dois lados de |G| = |órbita| x |estabilizador|.
AcaoS4 := function()
    local G;
    G := SymmetricGroup(4);
    return rec(
        ordem := Size(G),
        orbitaPonto := Orbit(G, 1),
        estabilizadorPonto := Size(Stabilizer(G, 1)),
        orbitaTransposicao := Length(Orbit(G, (1,2),
            function(x, g) return x ^ g; end)),
        centralizadorTransposicao := Size(Centralizer(G, (1,2))));
end;

# ------------------------------------------------------------------
# Tabela de Cayley de S3 com a = (1,2,3) e b = (1,2).
# A ordem dos elementos é [e, a, a², b, ab, a²b] e cada célula é o
# produto calculado pelo GAP (convenção do GAP para permutações).
# ------------------------------------------------------------------

CayleyS3 := function()
    local a, b, elementos, rotulos, tabela, i, j, produto;
    a := (1,2,3);
    b := (1,2);
    elementos := [(), a, a^2, b, a*b, a^2*b];
    rotulos := ["e", "a", "a²", "b", "ab", "a²b"];
    tabela := [];
    for i in [1 .. 6] do
        tabela[i] := [];
        for j in [1 .. 6] do
            produto := elementos[i] * elementos[j];
            tabela[i][j] := rotulos[Position(elementos, produto)];
        od;
    od;
    return rec(rotulos := rotulos, tabela := tabela,
               elementos := List(elementos, String));
end;

# Sinal das permutações de S4: quantas pares, quantas ímpares.
# O núcleo do homomorfismo sinal é A4 — contado elemento a elemento
# (SignHomomorphism não existe na biblioteca central).
SinalS4 := function()
    local pares, impares, g;
    pares := 0;
    impares := 0;
    for g in Elements(SymmetricGroup(4)) do
        if SignPerm(g) = 1 then
            pares := pares + 1;
        else
            impares := impares + 1;
        fi;
    od;
    return rec(pares := pares, impares := impares);
end;

# ------------------------------------------------------------------
# A página do álbum em SVG (grafico): duas fileiras de selos com
# os tamanhos das classes de conjugação de S4 e de A5. A altura de
# cada selo é proporcional ao tamanho da classe; o valor facial é
# o próprio tamanho. Determinístico: só inteiros calculados acima.
# ------------------------------------------------------------------

# Moldura picotada de um selo: retângulo de papel, furos do picote
# ao redor (círculos na cor da página) e filete interno na cor da
# tinta. Devolve a lista de linhas SVG.
MolduraSelo := function(x, y, largura, altura, cor)
    local linhas, passo, cx, cy;
    linhas := [];
    Add(linhas, Concatenation(
        "<rect x=\"", String(x), "\" y=\"", String(y),
        "\" width=\"", String(largura), "\" height=\"", String(altura),
        "\" fill=\"#fdf8ec\" stroke=\"#c9b896\"/>"));
    passo := 14;
    cx := x + 7;
    while cx < x + largura do
        Add(linhas, Concatenation(
            "<circle cx=\"", String(cx), "\" cy=\"", String(y),
            "\" r=\"4\" fill=\"#f3ead8\"/>",
            "<circle cx=\"", String(cx), "\" cy=\"",
            String(y + altura), "\" r=\"4\" fill=\"#f3ead8\"/>"));
        cx := cx + passo;
    od;
    cy := y + 7;
    while cy < y + altura do
        Add(linhas, Concatenation(
            "<circle cx=\"", String(x), "\" cy=\"", String(cy),
            "\" r=\"4\" fill=\"#f3ead8\"/>",
            "<circle cx=\"", String(x + largura), "\" cy=\"",
            String(cy), "\" r=\"4\" fill=\"#f3ead8\"/>"));
        cy := cy + passo;
    od;
    Add(linhas, Concatenation(
        "<rect x=\"", String(x + 10), "\" y=\"", String(y + 10),
        "\" width=\"", String(largura - 20), "\" height=\"",
        String(altura - 20), "\" fill=\"none\" stroke=\"", cor,
        "\" stroke-width=\"2\"/>"));
    return linhas;
end;

# Uma fileira de selos para as classes de um grupo. `escala` é
# quantos pixels vale cada elemento da classe na altura do selo.
FileiraClasses := function(selo, yBase, escala)
    local ficha, linhas, x, i, classe, altura, largura;
    ficha := Ficha(selo);
    linhas := [];
    largura := 118;
    x := 70;
    Add(linhas, Concatenation(
        "<text x=\"70\" y=\"",
        String(yBase - 52 - escala * Maximum(ficha.tamanhosClasses) - 14),
        "\" font-family=\"Georgia,serif\" font-size=\"19\" ",
        "fill=\"#33302a\">", selo.nome, " — equação de classes: ",
        String(ficha.ordem), " = ", SomaTexto(ficha.tamanhosClasses),
        "</text>"));
    for i in [1 .. Length(ficha.classes)] do
        classe := ficha.classes[i];
        altura := 52 + escala * classe.tamanho;
        Append(linhas, MolduraSelo(x, yBase - altura, largura,
                                   altura, selo.cor));
        # valor facial: o tamanho da classe, grande, no selo
        Add(linhas, Concatenation(
            "<text x=\"", String(x + largura / 2), "\" y=\"",
            String(yBase - altura + 44),
            "\" text-anchor=\"middle\" font-family=\"Georgia,serif\" ",
            "font-size=\"30\" font-weight=\"bold\" fill=\"", selo.cor,
            "\">", String(classe.tamanho), "</text>"));
        # representante da classe, embaixo do valor
        Add(linhas, Concatenation(
            "<text x=\"", String(x + largura / 2), "\" y=\"",
            String(yBase - 16),
            "\" text-anchor=\"middle\" font-family=\"monospace\" ",
            "font-size=\"12\" fill=\"#33302a\">",
            classe.representante, "</text>"));
        x := x + largura + 26;
    od;
    # linha da base da fileira (a prateleira do álbum)
    Add(linhas, Concatenation(
        "<line x1=\"56\" y1=\"", String(yBase + 8),
        "\" x2=\"844\" y2=\"", String(yBase + 8),
        "\" stroke=\"#c9b896\" stroke-width=\"2\"/>"));
    return linhas;
end;

GraficoSVG := function()
    local linhas;
    linhas := [];
    Add(linhas, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"900\" height=\"560\" viewBox=\"0 0 900 560\">");
    Add(linhas, "<rect width=\"900\" height=\"560\" fill=\"#f3ead8\"/>");
    Add(linhas, "<text x=\"70\" y=\"52\" font-family=\"Georgia,serif\" font-size=\"27\" font-weight=\"bold\" fill=\"#33302a\">Álbum de selos — classes de conjugação</text>");
    Add(linhas, "<text x=\"70\" y=\"80\" font-family=\"Georgia,serif\" font-size=\"15\" fill=\"#6b6250\">Cada selo é uma classe; o valor facial é o tamanho dela. ARA 372 · cat. 372.02 e 372.05</text>");
    # S4: maior classe 8 -> escala 11 (altura máxima 52+88=140)
    Append(linhas, FileiraClasses(BuscaSelo("s4"), 252, 11));
    # A5: maior classe 20 -> escala 5 (altura máxima 52+100=152)
    Append(linhas, FileiraClasses(BuscaSelo("a5"), 508, 5));
    Add(linhas, "</svg>");
    return Junta(linhas, "\n");
end;
