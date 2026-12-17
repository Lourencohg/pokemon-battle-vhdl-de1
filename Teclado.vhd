library ieee;
use ieee.std_logic_1164.all;



ENTITY Teclado IS
PORT ( rst : IN STD_LOGIC; clk : IN STD_LOGIC; data : IN STD_LOGIC;
       mcode : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));
END Teclado;




ARCHITECTURE rtl OF Teclado IS
	SIGNAL cont : NATURAL RANGE 0 TO 10 := 0;
	SIGNAL data_received : STD_LOGIC_VECTOR(7 DOWNTO 0) := (OTHERS => '0');
	SIGNAL estado : NATURAL RANGE 0 TO 2 := 0;
	SIGNAL mcode_int : STD_LOGIC_VECTOR(7 DOWNTO 0) := (OTHERS => '0');
	CONSTANT F0 : STD_LOGIC_VECTOR(7 DOWNTO 0) := X"F0";

BEGIN
	mcode <= mcode_int;
	PROCESS(clk, rst)
	BEGIN
		IF (rst = '1') THEN
			cont <= 0; data_received <= X"00"; mcode_int <= X"00"; estado <= 0;
		ELSIF (falling_edge(clk)) THEN
			CASE cont IS
				WHEN 0 => 
					IF (data = '0') THEN cont <= 1; 
						END IF;
				
				WHEN 1 TO 8 => data_received(cont - 1) <= data; cont <= cont + 1;
				
				WHEN 9 => cont <= cont + 1;
				
				WHEN 10 =>
				IF (data = '1') THEN
					CASE estado IS
					
					WHEN 0 => 
						IF (data_received /= F0) THEN 
							mcode_int <= data_received; estado <= 1; 
						END IF;
					
					WHEN 1 => 
						IF (data_received = F0) THEN estado <= 2;
						
						ELSE IF (data_received /= F0) THEN 
							mcode_int <= data_received; estado <= 1; 
						END IF;
						
				END If;
		
				WHEN 2 => 
					IF (data_received = mcode_int) THEN 
						mcode_int <= X"00"; estado <= 0;
					ELSE IF (data_received /= F0) THEN 
						mcode_int <= data_received; estado <= 1; 
					END IF; 
				
				END IF;
				
				END CASE;
				
			END IF;
			
			cont <= 0;
			
			END CASE;
		END IF;
	
END PROCESS;
END rtl;
