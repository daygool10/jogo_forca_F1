#!/bin/bash

#exibe o cabeçalho do jogo no terminal
tema(){
echo -e "\033[1;31m==========================================\033[0m"
echo "                JOGO DA FORCA             "
echo "                TEMA: FORMULA 1           "
echo -e "\033[1;31m==========================================\033[0m"
}

#variáveis globais para armazenar o placar do jogador
#elas são incrementadas ao longo das partidas
vitorias=0
derrotas=0

#função responsável por desenhar a forca de acordo com o número de tentativas restantes
#quanto menor o número de tentativas, mais completo o desenho do boneco fica
desenhar_forca() {
    case $tentativas in
    6)
       echo "+-----+ "
       echo "|       "
       echo "|       "
       echo "|       "
       echo "|       "
       echo "|       "
       ;;
    5)
       echo "+-----+ "
       echo "|   |   "
       echo "|   O   "
       echo "|       "
       echo "|       "
       echo "|       "
       ;;
    4)
       echo "+-----+ "
       echo "|   |   "
       echo "|   O   "
       echo "|   |   "
       echo "|       "
       echo "|       "
       ;;
    3)
       echo "+-----+ "
       echo "|   |   "
       echo "|   O   "
       echo "|  /|   "
       echo "|       "
       echo "|       "
       ;;
    2)
       echo "+-----+ "
       echo "|   |   "
       echo "|   O   "
       echo "|  /|\  "
       echo "|       "
       echo "|       "
       ;;
    1)
       echo "+-----+ "
       echo "|   |   "
       echo "|   O   "
       echo "|  /|\  "
       echo "|  /    "
       echo "|       "
       ;;
    0)
       echo "+-----+ "
       echo "|   |   "
       echo "|   O   "
       echo "|  /|\  "
       echo "|  / \  "
       echo "|       "
       ;;
    esac
} 

#função principal que executa uma rodada do jogo
game_loop() {

#lista de palavras possiveis (tema formula 1)
#um array é utilizado para facilitar a escolha aleatória
palavras=("CORRIDA" "PILOTO" "SENNA" "VERSTAPPEN" "CIRCUITO" "PISTA" "EQUIPE" "MCLAREN" "ALPINE" "HAMILTON" "LARGADA" "INTERLAGOS" "LECLERC" "MONACO" "JEEDAH" "MERCEDES" "RUSSELL" "CARRO" "VOLANTE" "TECNOLOGIA" "ULTRAPASSAGEM" "BRITA" "WILLIAMS" "FERRARI" "PROST" "BORTOLETO" "SILVERSTONE" "BANDEIRA" "CAMPEONATO" "TEMPORADA" "TORCIDA" "CAPACETE" "CHICANE" "SAINZ" "PIASTRI" "NORRIS" "ANTONELLI" "MONZA" "BAHREIN" "BARRICHELLO" "LOTUS")

#seleciona uma palavra aleatória usando $RANDOM
#o operador % garante que o índice fique dentro do tamanho do array
palavra=${palavras[$RANDOM % ${#palavras[@]}]}

#armazena o tamanho da palavra para uso nos loops
tamanho=${#palavra}

#define o número máximo de tentativas
tentativas=6

#strings para armazenar letras corretas e erradas digitadas pelo jogador
letras_corretas=""
letras_erradas=""

#variavel que guarda a palavra oculta
oculta=""

#cria a palavra oculta com base no tamanho da palavra original
for ((i=0; i<tamanho; i++)); do
    oculta+="_"
done


#loop principal do jogo (continua enquanto houver tentativas)
while [ $tentativas -gt 0 ]; do
    #deixa a saída “limpa” a cada partida
    clear
    tema
    #exibe o estado atual da forca
    desenhar_forca
    
    #mostra a palavra com espaços entre as letras (melhor visualização)
    echo "-------------------------------"
    echo -e "\033[1;35mPalavra: $(echo $oculta | sed 's/./& /g')\033[0m"
    echo "-------------------------------"
    
    #mostra informações do jogo
    echo -e "\033[1;35mTentativas restantes: $tentativas\033[0m"
    echo "-------------------------------"
    echo -e "\033[1;35mLetras erradas: $letras_erradas\033[0m"
    echo "-------------------------------"
    
    
    #le o palpite do jogador
    read -p "Digite uma letra: " palpite
    
    #converte a entrada para maiúscula (padronização)
    palpite=${palpite^^}

    # validação: aceita apenas UMA letra de A a Z
    if [[ ! $palpite =~ ^[A-Z]$ ]]; then
        echo -e "\033[1;31mDigite apenas UMA letra!\033[0m"
        sleep 1
        continue #volta para o início do loop
    fi

    # verifica se a letra já foi digitada antes
    if [[ "$letras_corretas$letras_erradas" == *"$palpite"* ]]; then
        echo -e "\033[1;31mVocê já tentou essa letra!\033[0m"
        sleep 1
        continue
    fi

    #verifica se a letra existe na palavra
    if [[ $palavra == *"$palpite"* ]]; then
        echo -e "\033[1;32mAcertou!\033[0m"
        sleep 1
        
        #adiciona a letra a lista de corretas
        letras_corretas+="$palpite "
        
        #atualiza a palavra oculta revelando as posições corretas
        for ((i=0; i<tamanho; i++)); do
            if [[ ${palavra:$i:1} == "$palpite" ]]; then
                oculta="${oculta:0:$i}$palpite${oculta:$i+1}"
            fi
        done
    else
        echo -e "\033[1;31mErrou!\033[0m"
        sleep 1
        
        #diminui o número de tentativas
        tentativas=$((tentativas-1))
        
        #adicionar à lista de letras erradas
        letras_erradas+="$palpite, "
  
    fi

    #verifica condição de vitória (palavra completa)
    if [[ $oculta == $palavra ]]; then
        echo -e "\033[1;32m🎉 Parabéns! Você venceu: $palavra!\033[0m"
        vitorias=$((vitorias+1))
        break
    fi
    
done
    
    #caso o jogador perca (tentativas chegam a zero)
    if [[ $tentativas -eq 0 ]]; then
        tentativas=0
        desenhar_forca 
        echo -e "\033[1;31m💀 Game Over! A palavra era: $palavra!\033[0m"
        derrotas=$((derrotas+1))
    fi
}

#loop principal do programa (permite jogar várias vezes)
while true; do
    game_loop
    
    #exibe o placar acumulado
    echo -e "Placar: \033[1;32mVitorias = $vitorias\033[0m | \033[1;31mDerrotas = $derrotas\033[0m"
    
    #pergunta se o jogador deseja continuar jogando
    read -p "Deseja jogar novamente? (s/n): " resposta
    
    #converte para minúsculas
    resposta=${resposta,,}
    
    #se a resposta for diferente de s, encerra o jogo
    if [[ $resposta != "s" ]]; then
         echo -e "\033[1;33mObrigado(a) por jogar! Até a próxima!\033[0m"
         exit 0
    fi
done


