# UCI Languages

![Versão 1.0.2](docs/badges/version.svg) ![Q-SYS Designer 10.5.1 F6](docs/badges/designer.svg) [![Licença GPLv3](docs/badges/license.svg)](LICENSE)

Use a mesma UCI em português, inglês e espanhol. Cada botão conserva seu ID e sua ação quando o operador muda o idioma. O integrador pode editar as legendas no catálogo ou importar uma planilha.

[![Baixar Q-SYS ZIP](docs/badges/download.svg)](https://github.com/aronscolaro/qsys-uci-languages/raw/refs/heads/main/downloads/qsys-uci-languages.zip)　[SHA-256](downloads/SHA256SUMS.txt)　·　**Developed by Aron Scolaro**　·　[aronscolaro.com](https://aronscolaro.com)

![Catálogo de traduções com Compartilhar tela nos três idiomas](docs/images/uci-languages-01-catalog.png)

O catálogo mostra as três traduções de **B001** e a legenda que aparece no idioma ativo.

Experimente buscar **reuniao** para localizar **Reunião**. Se a colagem perder as tabulações no Windows, use CSV com o cabeçalho **ID;Grupo;PT;EN;ES**. A exportação usa tabulações.

Extraia o ZIP e instale apenas **Plugins/UCI Languages.qplug**. O adaptador **vincular-botoes.lua** é opcional.

## Galeria e configuração

Emulação local no Q-SYS Designer 10.5.1 para Windows.

<details>
<summary>Capacidade e tipo de botão</summary>

![Propriedades com 32 botões do tipo Trigger](docs/images/uci-languages-properties.png)

</details>

<details>
<summary>Importação CSV e exportação para planilha</summary>

![Entrada CSV para B002 e saída com os registros B001 e B002](docs/images/uci-languages-03-sheet.png)

</details>

## Começar com um botão

1. Abra o arquivo `.qplug` no Windows e aceite a instalação. No Designer, arraste **Plugins → Utilities → UCI Languages** para o esquema. [Instalação de plugins Q-SYS](https://help.qsys.com/DeveloperHelp/Content/Getting_Started/Building_a_Plugin.htm)
2. Nas propriedades do componente, defina **Botões**. O padrão é 32 e a capacidade configurável vai de 1 a 512 por instância. **Tipo dos botões** define o comportamento dos botões fornecidos por essa instância. Use **Trigger** para um comando de toque, **Momentary** para pressionar e soltar ou **Toggle** para alternar um estado.
3. Entre em **Emulate** com **F6**. Abra o componente e selecione **B001** no **Catálogo**. Preencha o grupo e as três traduções. Confirme cada campo com Enter ou ao sair da edição. Salve o arquivo do projeto para conservar os ajustes feitos em emulação. [Modo Emulate do Designer](https://help.qsys.com/Content/Q-Sys_Designer/003_Emulate_Mode.htm)
4. Em modo **Design**, abra a aba cujo intervalo contém **B001**. Copie o botão identificado como **B001** e o seletor **Idioma da UCI** para a página da sala. Mantenha o texto do botão sob controle da legenda dinâmica ao personalizar sua aparência.
5. Nas propriedades do componente, habilite a saída **B001 → Ação** em **Control Pins** e ligue-a ao comando desejado. Em **F6**, alterne os três idiomas e pressione B001 para conferir o comando. O plugin escreve a legenda do botão e a saída de texto **B001 → Legenda**. A ação ocorre ao pressionar o botão. [Metadados de controles](https://help.qsys.com/Content/Control_Scripting/Using_Lua_in_Q-Sys/Control_Aspects_Metadata.htm)

## Operar um catálogo grande

O ID pertence ao botão em todo o projeto. **B042** continua sendo o mesmo controle ao trocar o grupo, traduzir a legenda ou importar registros em outra ordem. As abas de colocação reúnem até 64 botões cada e identificam cada controle pelo ID, inclusive no modo Design.

Na interface do operador, coloque **Idioma da UCI** em uma **Shared Layer** usada em todas as páginas. A pessoa poderá trocar o idioma na própria tela de apresentação, áudio ou câmeras. Ajuste a largura de cada botão usando a legenda mais longa dos três idiomas e confira o resultado no tamanho do touchscreen. [Camadas compartilhadas da UCI](https://help.qsys.com/Content/Schematic_Library/device_controller_proxy.htm)

- **Busca** encontra o ID, o grupo ou trechos em qualquer dos três idiomas. Por exemplo, digitar *camera* também encontra *câmera* e *cámara*.
- **Grupo** pode ser uma sala, página ou função. O catálogo abre em **Em uso** para mostrar os botões já cadastrados. **Pendentes** mostra os que ainda precisam de tradução. O detalhe indica os idiomas que faltam. **Livres** localiza os IDs disponíveis.
- **Ir ao próximo livre** abre um ID para cadastro. A lista tem 12 resultados por página. Ao completar a última tradução de um botão sob o filtro **Pendentes**, o editor permanece nesse ID até a próxima seleção.
- **Prévia** mostra a legenda efetiva no idioma escolhido para a UCI. Se a tradução estiver vazia, o plugin procura português, depois inglês e espanhol. Um ID completamente vazio mostra o próprio código.
- **Idioma da UCI** vale para as cópias de controles da mesma instância. Para salas ou painéis que precisam de idiomas simultâneos, use instâncias separadas com os respectivos controles. Para sincronizar instâncias do mesmo projeto, conecte a saída **Idioma da UCI** da instância principal à entrada correspondente das demais e exponha na tela o seletor principal.

## Editar no Excel ou Google Sheets

1. No catálogo, selecione o grupo ou a busca desejada. Para montar uma planilha com todos os IDs disponíveis desde o início, escolha **Mostrar → Todos**. Na aba **Planilha**, clique em **Gerar tabela filtrada**. Selecione e copie o texto da caixa da direita e cole na célula A1 da planilha. A exportação inclui todas as páginas do filtro.
2. Edite as cinco colunas **ID**, **Grupo**, **PT**, **EN** e **ES**. Você pode ordenar as linhas ou devolver apenas parte delas. Inclua o cabeçalho ao copiar as células de volta para a caixa da esquerda.
3. Clique em **Conferir alterações**. A revisão mostra quantos botões mudam e quantos campos preenchidos serão esvaziados. Um ID repetido, fora da capacidade configurada ou um registro com a quantidade errada de colunas impede a aplicação de todo o lote.
4. Clique em **Aplicar alterações**. Cada linha atualiza o seu ID. Células vazias limpam os campos correspondentes. Os IDs omitidos conservam seus dados. Salve o projeto.

Se a colagem perder as tabulações no Windows, a entrada também aceita CSV. Use o mesmo separador em todas as linhas, ponto e vírgula ou vírgula. Mantenha o cabeçalho e coloque entre aspas duplas um campo que contenha o separador. Por exemplo, copie estas duas linhas.

~~~text
ID;Grupo;PT;EN;ES
B002;Reunião;Câmera;Camera;Cámara
~~~

A exportação continua em texto separado por tabulações (TSV), como na cópia de células de uma planilha. Os campos admitem acentos, aspas, tabulações e quebras de linha entre aspas. Ao reduzir **Botões**, as traduções acima do novo limite ficam guardadas para quando a capacidade voltar a crescer. Mantenha a capacidade suficiente para os controles que já estão colocados ou ligados no projeto.

## Usar botões existentes da UCI Toolbox

1. No componente do plugin, configure o **Code Name** como **IdiomasSala** e permita acesso por script. Em versões que usam Named Components, atribua esse nome ao componente. [Acesso por Code Name](https://help.qsys.com/Content/Control_Scripting/Using_Lua_in_Q-Sys/Component.htm)
2. Na aba **Script** da UCI, acrescente o conteúdo de **vincular-botoes.lua**. A associação automática usa o **Control Name** do botão, por exemplo **B042**. Para conservar um nome que o seu script já usa, acrescente uma entrada à tabela **aliases**, como `B042 = "BtnSilenciar"`. [Script da UCI](https://help.qsys.com/Content/Schematic_Library/device_controller_proxy.htm)
3. Copie o seletor **Idioma da UCI** do plugin para a interface. O adaptador acompanha a saída **Caption042** e atualiza a propriedade **Legend** do controle associado. A lógica de toque continua no botão existente. Classes CSS que definem o conteúdo do botão e scripts que reescrevem a legenda precisam ser ajustados para usar o mesmo texto.

O adaptador atende botões da **UCI Toolbox** com legenda programável. Para controles copiados diretamente de componentes nativos de áudio, use o botão do plugin ligado ao pino de ação correspondente, ou encaminhe a saída de legenda à lógica de apresentação da sala. [Metadados e tipos de controle compatíveis](https://help.qsys.com/Content/Control_Scripting/Using_Lua_in_Q-Sys/Control_Aspects_Metadata.htm)

## Validação

Os testes em Lua 5.3 simulam os controles e o temporizador do Q-SYS. Cobrem a edição e a troca rápida de idioma com 512 IDs, importação fora de ordem, validação de lotes, persistência do catálogo, preservação do estado dos botões e o adaptador da UCI Toolbox. A busca sem acentos e a colagem CSV foram verificadas no Designer 10.5.1 para Windows. O desempenho no Core e na tela de toque ainda requer validação.

Para executar a simulação, rode `lua tests/simulate.lua` na raiz do repositório usando Lua 5.3.

## Licença

Developed by Aron Scolaro · [GPLv3](LICENSE).
