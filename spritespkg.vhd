package spritespkg is

  type t_pos_sprite is array (0 to 3) of natural range 0 to 159;

  constant SPR_Y : t_pos_sprite := (
    0 =>  64,   -- slot 0: SQUIRTLE (costas), base do desenho na linha 48 do sprite
    1 =>  56,   -- slot 1: PIKACHU (costas), base do desenho na linha 56 do sprite
    2 =>  12,   -- slot 2: CHARMANDER (frente), base do desenho na linha 50 do sprite
    3 =>  15    -- slot 3: BULBASAUR (frente), base do desenho na linha 47 do sprite
  );

end package spritespkg;
