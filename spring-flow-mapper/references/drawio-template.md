# Template draw.io

O draw.io usa um XML chamado `mxfile` que contém um ou mais `diagram` (uma aba/página cada). Cada diagrama tem células (`mxCell`) que são as caixas e setas.

## Estrutura mínima de um arquivo

```xml
<mxfile host="app.diagrams.net" modified="2026-01-01T00:00:00.000Z" agent="spring-flow-mapper" version="24.0.0">
  <diagram id="diagrama1" name="metodoX">
    <mxGraphModel dx="800" dy="600" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="850" pageHeight="1100" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        <!-- células aqui -->
      </root>
    </mxGraphModel>
  </diagram>
  <!-- mais <diagram> para outros métodos da mesma classe -->
</mxfile>
```

## Estilos por tipo (cores)

Copie esses styles tal qual — eles renderizam bem no draw.io e seguem a convenção de cores da skill.

```
Entry (verde):     rounded=1;whiteSpace=wrap;html=1;fillColor=#d5e8d4;strokeColor=#82b366;fontStyle=1;
Service (azul):    rounded=1;whiteSpace=wrap;html=1;fillColor=#dae8fc;strokeColor=#6c8ebf;
Repo (roxo):       rounded=1;whiteSpace=wrap;html=1;fillColor=#e1d5e7;strokeColor=#9673a6;
External (laranja):rounded=1;whiteSpace=wrap;html=1;fillColor=#ffe6cc;strokeColor=#d79b00;
Kafka pub (verm.): rounded=1;whiteSpace=wrap;html=1;fillColor=#f8cecc;strokeColor=#b85450;
Decision (amar.):  rhombus;whiteSpace=wrap;html=1;fillColor=#fff2cc;strokeColor=#d6b656;
End (cinza):       ellipse;whiteSpace=wrap;html=1;fillColor=#f5f5f5;strokeColor=#666666;fontStyle=1;
Error (b. verm.):  rounded=1;whiteSpace=wrap;html=1;fillColor=#ffffff;strokeColor=#b85450;strokeWidth=2;dashed=1;
```

## Célula de caixa (vertex)

```xml
<mxCell id="N" value="Texto da caixa" style="<estilo de cima>" vertex="1" parent="1">
  <mxGeometry x="40" y="40" width="200" height="60" as="geometry" />
</mxCell>
```

## Célula de seta (edge)

```xml
<mxCell id="E1" style="endArrow=classic;html=1;rounded=0;" edge="1" parent="1" source="ID_ORIGEM" target="ID_DESTINO">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

Para setas com label (ex: "sim" / "não" saindo de um losango), use `value="sim"` na própria edge.

## Layout — math para não ter overlap

Coordenadas são absolutas em pixels. **Sempre aplique a fórmula** abaixo, nunca posicione "no olho".

### Constantes (canvas padrão 850px wide)

| Constante | Valor | Uso |
|---|---|---|
| `MAIN_X` | 305 | x da caixa default (240px) centralizada |
| `LEFT_X` | 40 | branch esquerdo / catch de erro |
| `RIGHT_X` | 570 | branch direito |
| `Y_START` | 40 | y do primeiro nó |
| `GAP_Y` | 40 | espaço vertical entre caixas |
| `BOX_W` | 240 | largura default de caixa retangular |
| `DECISION_W` | 200 | largura do losango |
| `DECISION_H` | 80 | altura do losango |
| `END_W` | 220 | largura da elipse de fim |
| `END_H` | 40 | altura da elipse de fim |

### Altura da caixa por número de linhas no `value`

| Linhas (separadas por `&#10;`) | Altura |
|---|---|
| 1 | 50 |
| 2 | 60 |
| 3 | 80 |
| 4 | 100 |
| 5+ | 30 + (linhas × 18), arredonde para múltiplo de 10 |

Se você não tem certeza do wrapping, **arredonde para cima**. Caixa apertada demais é o pior caso (texto cortado).

### Fórmula do próximo y

```
y_next = y_atual + altura_caixa_atual + GAP_Y
```

Aplique cumulativamente. Mantenha um "cursor" mental enquanto gera o XML.

### Branches a partir de losango

1. Losango em `MAIN_X` (ajuste: `x = MAIN_X + (BOX_W - DECISION_W)/2 = 325`), no `y_cursor`.
2. Caixa do branch esquerdo (ex.: "não") em `LEFT_X`, **mesmo y** do losango (ou ligeiramente abaixo para acomodar a edge: `y_branch = y_losango + DECISION_H/2`).
3. Caixa do branch direito (ex.: "sim") em `RIGHT_X`, mesmo y.
4. Se ambos branches **convergem** para a próxima caixa do fluxo principal:
   ```
   y_merge = y_branches + max(altura_left, altura_right) + GAP_Y
   ```
   Próxima caixa do fluxo principal volta a `MAIN_X` em `y_merge`.
5. Se um dos branches **termina** (ex.: `return 400` num lado), só desça pelo lado que continua.

### Tratamento de erro (catch/throw)

Caixas de erro ficam **off-side**, alinhadas verticalmente com a operação que dispara o erro:
- Posição padrão: `LEFT_X` (esquerda).
- Mesmo `y` da caixa de origem do erro (não abaixo — paralelo).
- Edge **tracejada**: adicione `dashed=1` no style da edge.

Se a coluna esquerda já está ocupada por um branch de decisão, use `RIGHT_X` ou empilhe verticalmente em `LEFT_X` separando por `GAP_Y`.

### Page height — não deixe vazar

`pageHeight` do `mxGraphModel` deve ser ≥ `y_cursor_final + 100`. Não confie no default `1100`. Para fluxos longos (consumer com try/catch/finally, scheduler complexo), use `pageHeight="1500"` ou `"1800"`.

Calcule antes de fechar o XML: somar todos os `height` das caixas do main + `GAP_Y` × (n_caixas - 1) + 200 de margem.

### Edges entre nós

- Caminho feliz: edge sólida `endArrow=classic;html=1;`
- Erro: tracejada `endArrow=classic;html=1;dashed=1;`
- Label de branch (sim/não): `value="sim"` na própria edge, com `edgeStyle=orthogonalEdgeStyle` se quiser segmentos retos

Roteamento: o draw.io faz auto-routing das edges quando você fornece `source` e `target` — não precisa especificar pontos intermediários, exceto se quiser forçar um caminho ortogonal específico.

## Exemplo completo: endpoint POST /orders com validação e branch

```xml
<mxfile host="app.diagrams.net" agent="spring-flow-mapper" version="24.0.0">
  <diagram id="d1" name="createOrder">
    <mxGraphModel dx="800" dy="600" grid="1" gridSize="10" page="1" pageWidth="850" pageHeight="1100">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />

        <mxCell id="entry" value="POST /orders&#10;Cria um pedido" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#d5e8d4;strokeColor=#82b366;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="320" y="40" width="200" height="60" as="geometry" />
        </mxCell>

        <mxCell id="valid" value="Payload válido?" style="rhombus;whiteSpace=wrap;html=1;fillColor=#fff2cc;strokeColor=#d6b656;" vertex="1" parent="1">
          <mxGeometry x="340" y="140" width="160" height="80" as="geometry" />
        </mxCell>

        <mxCell id="badreq" value="400 Bad Request" style="ellipse;whiteSpace=wrap;html=1;fillColor=#f5f5f5;strokeColor=#666666;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="120" y="160" width="160" height="40" as="geometry" />
        </mxCell>

        <mxCell id="svc" value="Cria pedido" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#dae8fc;strokeColor=#6c8ebf;" vertex="1" parent="1">
          <mxGeometry x="320" y="260" width="200" height="40" as="geometry" />
        </mxCell>

        <mxCell id="repo" value="Persiste no banco" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#e1d5e7;strokeColor=#9673a6;" vertex="1" parent="1">
          <mxGeometry x="320" y="340" width="200" height="40" as="geometry" />
        </mxCell>

        <mxCell id="pub" value="Publica evento order-created" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#f8cecc;strokeColor=#b85450;" vertex="1" parent="1">
          <mxGeometry x="320" y="420" width="200" height="40" as="geometry" />
        </mxCell>

        <mxCell id="end" value="201 Created&#10;OrderResponse" style="ellipse;whiteSpace=wrap;html=1;fillColor=#f5f5f5;strokeColor=#666666;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="320" y="500" width="200" height="50" as="geometry" />
        </mxCell>

        <mxCell id="e1" style="endArrow=classic;html=1;" edge="1" parent="1" source="entry" target="valid"><mxGeometry relative="1" as="geometry" /></mxCell>
        <mxCell id="e2" value="inválido" style="endArrow=classic;html=1;" edge="1" parent="1" source="valid" target="badreq"><mxGeometry relative="1" as="geometry" /></mxCell>
        <mxCell id="e3" value="ok" style="endArrow=classic;html=1;" edge="1" parent="1" source="valid" target="svc"><mxGeometry relative="1" as="geometry" /></mxCell>
        <mxCell id="e4" style="endArrow=classic;html=1;" edge="1" parent="1" source="svc" target="repo"><mxGeometry relative="1" as="geometry" /></mxCell>
        <mxCell id="e5" style="endArrow=classic;html=1;" edge="1" parent="1" source="repo" target="pub"><mxGeometry relative="1" as="geometry" /></mxCell>
        <mxCell id="e6" style="endArrow=classic;html=1;" edge="1" parent="1" source="pub" target="end"><mxGeometry relative="1" as="geometry" /></mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

## Convenção "lógica comum" (vários entry points → mesmo helper)

Quando 2+ entry points da mesma classe delegam para um método utilitário compartilhado (típico em `@RabbitListener` fast/bulk ou `@Scheduled` startup/agendado), evite duplicar o fluxo. Em vez disso:

1. Para cada entry point, gere uma aba minimalista contendo: nó verde da entrada, nó azul da chamada delegando para o helper, e uma "nota" lateral apontando para a aba comum:
   ```xml
   <mxCell id="note" value="OBS: ver diagrama '&lt;nomeHelper&gt; (lógica comum)' para detalhes" style="text;html=1;align=center;verticalAlign=middle;fontSize=11;fontStyle=2;" vertex="1" parent="1">
     <mxGeometry x="240" y="230" width="400" height="40" as="geometry" />
   </mxCell>
   ```
2. Crie uma aba adicional chamada `<nomeHelper> (lógica comum)` com o fluxograma completo do método privado.

O nome da aba (atributo `name` do `<diagram>`) é o que aparece como label da aba inferior no draw.io — use um nome descritivo, não o ID interno.

## Cuidados ao gerar XML

- IDs de células devem ser únicos dentro de um `mxGraphModel`
- Use `&#10;` para quebra de linha dentro de `value`
- Use `&quot;` em vez de aspas literais dentro de `value` (ex: nomes de tópico Kafka)
- Não esqueça dos `mxCell` de `id="0"` e `id="1"` no início — eles são exigidos
- `name` do `diagram` deve ser o nome do método (assim cada aba já fica nomeada)
