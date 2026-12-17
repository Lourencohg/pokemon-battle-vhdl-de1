-- SE LEMBRAR DE VERIFICAR PARA MUDAR O ATAQUE YAWN POR UM BITE

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pokedexpkg is

  constant N_POKEMON : natural := 4;
  constant R_MIN     : natural := 224;  -- aleatorio: r = R_MIN + lfsr(4 downto 0)

  constant PK_BULBASAUR  : natural := 0;
  constant PK_CHARMANDER : natural := 1;
  constant PK_SQUIRTLE   : natural := 2;
  constant PK_PIKACHU    : natural := 3;

  type t_efeito is (EF_NENHUM, EF_VENENO, EF_SONO, EF_PARALISIA);

  -- STATUS DO POKEMONS
  type t_pokemon is record
    hp_max      : natural range 0 to 511;
    velocidade  : natural range 0 to 255;
    dano_veneno : natural range 0 to 63;   -- hp_max / 8
    k_barra     : natural range 0 to 511;  -- largura = (hp * k_barra) >> 8
  end record;
  
  type t_pokedex is array (0 to N_POKEMON-1) of t_pokemon;

  -- Dados dos ataques
  
  -- acerta se lfsr(7 downto 0) < precisao ; efeito ocorre se lfsr < chance
  type t_golpe is record
    so_status : boolean;                 -- golpe sem dano
    precisao  : natural range 0 to 256;
    efeito    : t_efeito;
    chance    : natural range 0 to 256;
  end record;
  
  type t_golpes is array (0 to N_POKEMON-1, 0 to 3) of t_golpe;

  -- tabela de dano [atacante][golpe][defensor]
  -- efet: 0 = golpe de status, 1 = nao muito efetivo, 2 = normal, 3 = super efetivo
  
  type t_entrada_dano is record
    dano : natural range 0 to 511;
    efet : natural range 0 to 3;
  end record;
  
  type t_tab_dano is array (0 to N_POKEMON-1, 0 to 3, 0 to N_POKEMON-1) of t_entrada_dano;

  type t_equipe is array (0 to 1) of natural range 0 to N_POKEMON-1;

  -- nomes em codigos de caractere da fonte (codigo = ASCII - 32; 0 = espaco)
  type t_nome  is array (0 to 9) of natural range 0 to 63;
  type t_nomes is array (0 to N_POKEMON-1) of t_nome;
  type t_tamanhos is array (0 to N_POKEMON-1) of natural range 0 to 10;
  type t_nome_golpe  is array (0 to 11) of natural range 0 to 63;
  type t_nomes_golpe is array (0 to N_POKEMON-1, 0 to 3) of t_nome_golpe;
  type t_tam_golpe   is array (0 to N_POKEMON-1, 0 to 3) of natural range 0 to 12;

  constant POKEDEX : t_pokedex := (
    PK_BULBASAUR  => (hp_max => 105, velocidade =>  50, dano_veneno => 13, k_barra => 117),
    PK_CHARMANDER => (hp_max =>  99, velocidade =>  70, dano_veneno => 12, k_barra => 124),
    PK_SQUIRTLE   => (hp_max => 104, velocidade =>  48, dano_veneno => 13, k_barra => 118),
    PK_PIKACHU    => (hp_max =>  95, velocidade =>  95, dano_veneno => 11, k_barra => 129)
  );

  constant GOLPES : t_golpes := (
    PK_BULBASAUR => (
      0 => (so_status => false, precisao => 243, efeito => EF_NENHUM   , chance =>   0),  -- TACKLE
      1 => (so_status => false, precisao => 256, efeito => EF_NENHUM   , chance =>   0),  -- VINE WHIP
      2 => (so_status => true , precisao => 192, efeito => EF_SONO     , chance => 256),  -- SLEEP POWDER
      3 => (so_status => true , precisao => 192, efeito => EF_VENENO   , chance => 256)   -- POISONPOWDER
    ),
    PK_CHARMANDER => (
      0 => (so_status => false, precisao => 256, efeito => EF_NENHUM   , chance =>   0),  -- SCRATCH
      1 => (so_status => false, precisao => 256, efeito => EF_NENHUM   , chance =>   0),  -- EMBER
      2 => (so_status => false, precisao => 218, efeito => EF_NENHUM   , chance =>   0),  -- FIRE BLAST
      3 => (so_status => true , precisao => 218, efeito => EF_VENENO   , chance => 256)   -- TOXIC
    ),
    PK_SQUIRTLE => (
      0 => (so_status => false, precisao => 243, efeito => EF_NENHUM   , chance =>   0),  -- TACKLE
      1 => (so_status => false, precisao => 256, efeito => EF_NENHUM   , chance =>   0),  -- WATER GUN
      2 => (so_status => false, precisao => 256, efeito => EF_NENHUM   , chance =>   0),  -- ICE BEAM
      3 => (so_status => true , precisao => 192, efeito => EF_SONO     , chance => 256)   -- YAWN <- MUDAR DEPOIS?
    ),
    PK_PIKACHU => (
      0 => (so_status => false, precisao => 256, efeito => EF_NENHUM   , chance =>   0),  -- QUICK ATTACK
      1 => (so_status => false, precisao => 256, efeito => EF_PARALISIA, chance =>  26),  -- THUNDERSHOCK
      2 => (so_status => true , precisao => 256, efeito => EF_PARALISIA, chance => 256),  -- THUNDER WAVE
      3 => (so_status => false, precisao => 179, efeito => EF_PARALISIA, chance =>  77)   -- THUNDER
    )
  );

  constant TAB_DANO : t_tab_dano := (
    PK_BULBASAUR => (
      0 => ((dano =>  17, efet => 2), (dano =>  19, efet => 2), (dano =>  13, efet => 2), (dano =>  25, efet => 2)),  -- TACKLE
      1 => ((dano =>  15, efet => 1), (dano =>  20, efet => 1), (dano =>  66, efet => 3), (dano =>  48, efet => 2)),  -- VINE WHIP
      2 => ((dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0)),  -- SLEEP POWDER
      3 => ((dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0))   -- POISONPOWDER
    ),
    PK_CHARMANDER => (
      0 => ((dano =>  20, efet => 2), (dano =>  22, efet => 2), (dano =>  16, efet => 2), (dano =>  30, efet => 2)),  -- SCRATCH
      1 => ((dano =>  54, efet => 3), (dano =>  16, efet => 1), (dano =>  13, efet => 1), (dano =>  40, efet => 2)),  -- EMBER
      2 => ((dano => 102, efet => 3), (dano =>  32, efet => 1), (dano =>  26, efet => 1), (dano =>  78, efet => 2)),  -- FIRE BLAST
      3 => ((dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0))   -- TOXIC
    ),
    PK_SQUIRTLE => (
      0 => ((dano =>  17, efet => 2), (dano =>  19, efet => 2), (dano =>  13, efet => 2), (dano =>  25, efet => 2)),  -- TACKLE
      1 => ((dano =>  11, efet => 1), (dano =>  56, efet => 3), (dano =>  12, efet => 1), (dano =>  34, efet => 2)),  -- WATER GUN
      2 => ((dano =>  48, efet => 3), (dano =>  15, efet => 1), (dano =>  12, efet => 1), (dano =>  36, efet => 2)),  -- ICE BEAM
      3 => ((dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0))   -- YAWN SERIA LEGAL TROCAR ISSO POR BITE E ADICIONAR UM ATAQUE DO TIPO DARK
    ),
    PK_PIKACHU => (
      0 => ((dano =>  21, efet => 2), (dano =>  24, efet => 2), (dano =>  17, efet => 2), (dano =>  32, efet => 2)),  -- QUICK ATTACK
      1 => ((dano =>  11, efet => 1), (dano =>  28, efet => 2), (dano =>  48, efet => 3), (dano =>  17, efet => 1)),  -- THUNDERSHOCK
      2 => ((dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0), (dano =>   0, efet => 0)),  -- THUNDER WAVE
      3 => ((dano =>  21, efet => 1), (dano =>  55, efet => 2), (dano =>  90, efet => 3), (dano =>  33, efet => 1))   -- THUNDER
    )
  );

  constant NOMES : t_nomes := (
    PK_BULBASAUR  => (34, 53, 44, 34, 33, 51, 33, 53, 50,  0),  -- BULBASAUR
    PK_CHARMANDER => (35, 40, 33, 50, 45, 33, 46, 36, 37, 50),  -- CHARMANDER
    PK_SQUIRTLE   => (51, 49, 53, 41, 50, 52, 44, 37,  0,  0),  -- SQUIRTLE
    PK_PIKACHU    => (48, 41, 43, 33, 35, 40, 53,  0,  0,  0)   -- PIKACHU
  );

  constant NOME_TAM : t_tamanhos := (PK_BULBASAUR => 9, PK_CHARMANDER => 10, PK_SQUIRTLE => 8, PK_PIKACHU => 7);

  constant NOMES_GOLPE : t_nomes_golpe := (
    PK_BULBASAUR => (
      0 => (52, 33, 35, 43, 44, 37,  0,  0,  0,  0,  0,  0),  -- TACKLE
      1 => (54, 41, 46, 37,  0, 55, 40, 41, 48,  0,  0,  0),  -- VINE WHIP
      2 => (51, 44, 37, 37, 48,  0, 48, 47, 55, 36, 37, 50),  -- SLEEP POWDER
      3 => (48, 47, 41, 51, 47, 46, 48, 47, 55, 36, 37, 50)   -- POISONPOWDER
    ),
    PK_CHARMANDER => (
      0 => (51, 35, 50, 33, 52, 35, 40,  0,  0,  0,  0,  0),  -- SCRATCH
      1 => (37, 45, 34, 37, 50,  0,  0,  0,  0,  0,  0,  0),  -- EMBER
      2 => (38, 41, 50, 37,  0, 34, 44, 33, 51, 52,  0,  0),  -- FIRE BLAST
      3 => (52, 47, 56, 41, 35,  0,  0,  0,  0,  0,  0,  0)   -- TOXIC
    ),
	 
    PK_SQUIRTLE => (
      0 => (52, 33, 35, 43, 44, 37,  0,  0,  0,  0,  0,  0),  -- TACKLE
      1 => (55, 33, 52, 37, 50,  0, 39, 53, 46,  0,  0,  0),  -- WATER GUN
      2 => (41, 35, 37,  0, 34, 37, 33, 45,  0,  0,  0,  0),  -- ICE BEAM
      3 => (57, 33, 55, 46,  0,  0,  0,  0,  0,  0,  0,  0)   -- YAWN
    ),
	 
    PK_PIKACHU => (
      0 => (49, 53, 41, 35, 43,  0, 33, 52, 52, 33, 35, 43),  -- QUICK ATTACK
      1 => (52, 40, 53, 46, 36, 37, 50, 51, 40, 47, 35, 43),  -- THUNDERSHOCK
      2 => (52, 40, 53, 46, 36, 37, 50,  0, 55, 33, 54, 37),  -- THUNDER WAVE
      3 => (52, 40, 53, 46, 36, 37, 50,  0,  0,  0,  0,  0)   -- THUNDER
    )
  );

  constant GOLPE_TAM : t_tam_golpe := (
    PK_BULBASAUR => (0 => 6, 1 => 9, 2 => 12, 3 => 12),
    PK_CHARMANDER => (0 => 7, 1 => 5, 2 => 10, 3 => 5),
    PK_SQUIRTLE => (0 => 6, 1 => 9, 2 => 8, 3 => 4),
    PK_PIKACHU => (0 => 12, 1 => 12, 2 => 12, 3 => 7)
  );

  constant TIME_JOGADOR  : t_equipe := (PK_SQUIRTLE, PK_PIKACHU);
  constant TIME_OPONENTE : t_equipe := (PK_CHARMANDER, PK_BULBASAUR);

end package pokedexpkg;
