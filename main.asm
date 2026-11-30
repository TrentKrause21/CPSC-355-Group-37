/*
This is _______TODO
Created by:
Naaila Aziz: naaila.aziz@ucalgary.ca
Eric Chen: ze.chen1@ucalgary.ca
Andrew Fallow: andrew.fallow@ucalgary.ca
Trent Krause: trent.krause@ucalgary.ca
Spencer Nicks: spencer.nicks@ucalgary.cas

This game was created for the CPSC 355 group project

Enjoy!
*/

define(fp, x29)
define(lr, x30)

struct_name = 0           // 16 bytes for name
struct_hp = 16            // 4 bytes for hp
struct_max_hp = 20        // 4 bytes for max hp
struct_att = 24           // 4 bytes for attack
struct_def = 28           // 4 bytes for defense
struct_spd = 32           // 4 bytes for speed
struct_special_att = 36   // 4 bytes for special attack
struct_heal = 40          // 4 bytes for heal. The percentage of health any heal will give, baised off of max HP
struct_alloc = 44

// Local variables for battle_loop
enemy_struct_adr = 16                           // start of enemy struct
battle_alloc = -(16 + 8 + 8) & -16   // space for enemy struct and preservation of x19 and x20
battle_dealloc = -battle_alloc

main_alloc = -(16 + struct_alloc) & -16 // space for character struct
main_dealloc = -main_alloc

// Temporary, just trying to figure some stuff out
alt_alloc = -(16+4) & -16
alt_dealloc = -alt_alloc

attack_sr_alloc = -(16+(8*4)) & -16    // storage for preservation of registers. just in case
attack_sr_dealloc = -attack_sr_alloc  


special_sr_alloc = -(16 + 16 + 16) & -16          // TODO
special_sr_reg1 = 16
special_sr_reg2 = 32
special_sr_inputadr = 40 
special_sr_dealloc = -special_sr_alloc  

// special attacks
spec_entry_size = 16
spec_moves_size = 16
spec_e_name = 0             // offset of the name pointer in an entry
spec_e_func = 8             // offset of the function pointer in an entry
spec_count = 6              // how many moves exist in spec_table
spec_slots = 4              // how many players can know at once.
spec_mp = 8                 // offset of remaining uses of a move on spec_moves table
spec_max_mp = 12             // offset of max uses of a move on spec_moves table


heavy_strike_miss_chance = 35   // % chance Heavy Strike misses
jab_miss_chance = 20            // % chance each Double Jab hit misses
second_wind_percent = 30        // % of max hp Second Wind heals

spec_sr_alloc = -(16 + 16) & -16        // fp/lr + x19, x20
spec_sr_dealloc = -spec_sr_alloc
use_move_alloc = -(16 + 24) & -16       // fp/lr + x19, x20, x21
use_move_dealloc = -use_move_alloc
print_moves_alloc = -(16 + 16) & -16    // fp/lr + x19, x20
print_moves_dealloc = -print_moves_alloc
learn_move_alloc = -(16 + 32) & -16     // fp/lr + x19, x20, x21, x22
learn_move_dealloc = -learn_move_alloc
move_alloc = -(16 + 16) & -16           // used by the move functions: fp/lr + x19, x20
move_dealloc = -move_alloc

    .data
// Formatting Strings
fmt_break:        .string "-----------------------------------------------------------\n"
fmt_spacer:       .string "\n\n\n\n\n\n"
fmt_input_number: .string "%d"
fmt_input_word: .string "%s"
choice: .word 0 // Used to keep track of the player's choices


.balign 8
counter: .word 1 //Personal for upgrade event used to increment 

// Universal messages
fmt_invalid_input:  .string "That is not a valid input. Please try again.\n"

// Main title messages (i promise these look good when printing)
// Title screen art generated using https://www.asciiart.eu/text-to-ascii-art
fmt_welcome_screen1: .string "-----------------------------------------------Welcome to----------------------------------------------- \n"
fmt_welcome_screen2: .string "    _    ____  __  __          _                   _   ____                                              \n"
fmt_welcome_screen3: .string "   / \\  |  _ \\|  \\/  | ___  __| |   __ _ _ __   __| | |  _ \\  __ _ _ __   __ _  ___ _ __ ___  _   _ ___  \n"
fmt_welcome_screen4: .string "  / _ \\ | |_) | |\\/| |/ _ \\/ _`  |  / _` | '_ \\ / _` | | | | |/ _` | '_ \\ / _` |/ _ \\ '__/ _ \\| | | / __| \n"
fmt_welcome_screen5: .string " / ___ \\|  _ <| |  | |  __/ (_| | | (_| | | | | (_| | | |_| | (_| | | | | (_| |  __/ | | (_) | |_| \\__ \\ \n"
fmt_welcome_screen6: .string "/_/   \\_\\_| \\_\\_|  |_|\\___|\\__,_|  \\__,_|_| |_|\\__,_| |____/ \\__,_|_| |_|\\__, |\\___|_|  \\___/ \\__,_|___/ \n"
fmt_welcome_screen7: .string "                                                                         |___/                           \n"
fmt_welcome_screen8: .string "-------------------------------------------------------------------------------------------------------- \n"
fmt_welcome_screen9: .string "         We have been expecting you.\n Lets start with a name, what should we call you gladiator?        \n"
welcome_screen: .dword fmt_welcome_screen1,fmt_welcome_screen2,fmt_welcome_screen3,fmt_welcome_screen4,fmt_welcome_screen5,fmt_welcome_screen6,fmt_welcome_screen7,fmt_welcome_screen8,fmt_welcome_screen9
fmt_name_given:   .string "Hello %s, I wont sugar coat it, you're in for a rough time.\n"
fmt_name_long:    .string "Sorry, that's too long of a name. Please try again.\n"
fmt_name_prompt:  .string "Enter a name (< 16 Characters):"
fmt_no_name:      .string "Sorry, I didn't catch your name there. Please try again.\n"
fmt_start_game:   .string "Are you ready to begin your journey to the top? \n1: Yes\n2: No\n"

// Gameplay messages
fmt_player_turn:    .string "It is %s's turn!\n"
fmt_player_options: .string "Options:\n 1: Attack\n 2: Heal\n 3:Special Move\n " //  block maybe???
fmt_player_attack:  .string "You attack! You deal %d damage to the %s.\n"
fmt_player_special: .string "%d: %s (%d/%d)\n"
fmt_player_skip_special: .string "5: go back\n"

fmt_heal:    .string "%s healed! Current hp %d/%d.\n"

fmt_battle_start:   .string "Battle begin! %s vs. %s\n"

fmt_damage_taken:   .string "%s has been attacked. %s is now at %hd/%hd HP\n"
fmt_dodge_success:  .string "%s has dodged an attack.\n"
fmt_continue_game_prompt:  .string "You've won your battle! Would you like to keep going?\n1: Yes\n2: No\n"
fmt_continue_game: .string "Alright then! But before we continue your fight, I've got a gift for you.\n"
fmt_game_quit:      .string "Alright then, enjoy your glory.\n"

fmt_game_over:      .string "%s has fallen. Game Over\n"

// Upgrade Messages
fmt_upgrade_blocked: .string "Hang on a second, it looks like there's someone blocking the path to the upgrades.\n"
fmt_upgrade_get: .string "For your bravery and strength in that last fight, you've earned yourself an upgrade!\n"
fmt_player_upgrade_standard: .string "Choose an option:\n1:Increase HP by %d\n2:Increase Attack by %d\n3:Increase defense by %d\n4:Increase speed by %d\n"
fmt_player_upgrade_attack: .string "Attack has been increased by %d\n"
fmt_player_upgrade_def: .string "Defense has been increased by %d\n"
fmt_player_upgrade_speed: .string "speed has been increased by %d\n"
fmt_player_upgrade_hp: .string "HP has been increased by %d\n"
// Enemy names ---- TODO: Come up with actual names
en_name1:       .string "Brutus the Butcher"
en_name2:       .string "Maximus IronJaw"
en_name3:       .string "The Crimson Retiarius"
en_name4:       .string "Gorath the Unbroken"    
en_names:   .dword en_name1, en_name2, en_name3, en_name4


/*
A array filled with special moves. The array can only store 4 moves. 
*/

//Abilities Names ----
spec_name1:     .string "Heavy Strike"      // 2x attack damage, 35% chance to miss
spec_name2:     .string "Fireball"          // attack + special attack damage, can't miss
spec_name3:     .string "Life Drain"        // attack + special attack damage, heals user for half of it
spec_name4:     .string "Second Wind"       // heals 30% of max hp
spec_name5:     .string "Double Jab"        // two hits of attack damage, each has a 20% chance to miss
spec_name6:     .string "Reckless Charge"   // 3x attack damage, user takes recoil (can't go below 1 hp)

// spec_table: every move in the game. Each entry is (name pointer, function pointer).
// A move function is called as:  move(x0 = user struct, x1 = target struct) -> x0 = 1 if target died, else 0
// To add a move: write the function, add a name string, add an entry here, bump spec_count.
    .balign 8

spec_table:
    .dword spec_name1, move_heavy_strike        // entry 0
    .dword spec_name4, move_second_wind         // entry 1
    .dword spec_name2, move_fireball            // entry 2
    .dword spec_name5, move_double_jab          // entry 3
    .dword spec_name3, move_life_drain          // entry 4
    .dword spec_name6, move_reckless_charge     // entry 5

// Special move messages
fmt_spec_header:        .string "Special moves:\n"
fmt_spec_slot:          .string "%d: %s\n"
fmt_spec_empty:         .string "%d: ---\n"
fmt_spec_back:          .string "0: Back\n"
fmt_spec_empty_chosen:  .string "There is no move in that slot.\n"
fmt_spec_used:          .string "%s used %s!\n"
fmt_spec_missed:        .string "But it missed!\n"
fmt_spec_recoil:        .string "%s is hurt by recoil! %s is now at %d/%d HP\n"
fmt_learn_new:          .string "%s learned %s!\n"
fmt_learn_known:        .string "%s already knows %s.\n"
fmt_learn_full:         .string "%s wants to learn %s, but already knows 4 moves.\nChoose a move to forget (0 to keep your current moves):\n"
fmt_learn_skip:         .string "%s did not learn %s.\n"
fmt_learn_forget:       .string "%s forgot %s and learned %s!\n"

.bss 
player_name: .skip 16 // allocate 16 bytes for the player name
spec_arr:   .skip 4
enemy_struct: .skip struct_alloc
time: .skip 16 // need for get_time

//array of 4 special move structs: *move table location, int uses, in max_uses
spec_moves: .skip (8+4+4)*4

    .text
    .balign 4
    .global main
    .global clear_input
main:
    stp     fp, lr, [sp, main_alloc]!
    mov     fp, sp

print_title:
    ldr     x0, =welcome_screen
    mov     x1, 9
    bl      print_ascii_art
    // Old code for printing title screen
    // ldr     x0, =fmt_break
    // bl      printf

    // ldr     x0, =fmt_title_screen   //  prints title screen
    // bl      printf                  //  Should only be used at the start of the game.

    // ldr     x0, =fmt_break
    // bl      printf


init_player:
    mov     w1, #100              //  health points
    mov     w2, #100              //  max hp
    mov     w3, #5                  //  attack
    mov     w4, #2                  //  deffense
    mov     w5, #8                  //  speed
    mov     w6, #0                  //  special attack  TODO unsure what value to store
    mov     w7, #5                  //  player heal strength
    ldr     x8, =player_name        //  address of the player name which is stores as an unitialized bss variable

    add     x28, fp, #16            //  x28 = head of character stats struct
    str     w1, [x28, struct_hp]
    str     w2, [x28, struct_max_hp]
    str     w3, [x28, struct_att]
    str     w4, [x28, struct_def]
    str     w5, [x28, struct_spd]
    str     w6, [x28, struct_special_att]
    str     w7, [x28, struct_heal]
    str     x8, [x28, struct_name]

get_player_name:
    ldr     x0, =fmt_name_prompt
    bl      printf

    ldr     x0, =fmt_input_word
    ldr     x1, =player_name           // Await input for name, store in the uninitialized bss variable player_name
    bl      scanf
    bl      clear_input
    mov     x0, 0
    ldr     x1, [x28, struct_name]
check_name_length:
    ldrb    w2, [x1, x0]
    cmp     w2, #0
    b.eq    name_end
    add     w0, w0, #1
    b       check_name_length
name_end:
    cmp     w0, #16 // If the player has inputted more than 16 characters, reprompt them for the name
    b.gt    name_too_long
    cmp     w0, #0
    b.eq    name_not_given

    b       name_given

name_too_long:  // If name is too long
    ldr     x0, =fmt_name_long
    bl      printf
    mov     x0, 0
    ldr     x1, [x28, struct_name]
clear_name_buffer:
    ldrb    w2, [x1, x0]
    cmp     w2, #0
    b.eq    clear_name_buffer_done
    mov     w2, 0
    strb    w2, [x1, x0]
    add     x0, x0, 1
    b       clear_name_buffer
clear_name_buffer_done:
    bl      clear_input
    b       get_player_name
name_not_given: // If no name is given
    ldr     x0, =fmt_no_name
    bl      printf
    b       get_player_name
name_given: // If name is given and name is ok
    ldr     x0, =fmt_name_long
    ldr     x0, =fmt_name_given
    ldr     x1, [x28, struct_name]
    bl      printf

    bl      print_break
// Starting special attacks: slot 1 = Heavy Strike, slot 2 = Fireball, slots 3-4 empty
    ldr     x9, =spec_arr
    mov     w10, #1
    strb    w10, [x9, #0]
    mov     w10, #2
    strb    w10, [x9, #1]
    strb    wzr, [x9, #2]
    strb    wzr, [x9, #3]

    // Starting special attacks: slot 1 = Heavy Strike, slot 2 = Second Wind, slot 3 = Fireball, slot 4 = Double Jab
    ldr     x9, =spec_moves
    ldr     x11, =spec_table
    //store moves, max mp/current mp
    //heavy strike
    mov     w12, 8
    str     x11, [x9, #0]
    str     w12, [x9, spec_mp]
    str     w12, [x9, spec_max_mp]
    //secondwind
    add     x9, x9, spec_moves_size
    add     x11, x11, spec_entry_size
    mov     w12, 5
    str     x11, [x9]
    str     w12, [x9, spec_mp]
    str     w12, [x9, spec_max_mp]

        //fireball
    add     x9, x9, spec_moves_size
    add     x11, x11, spec_entry_size
    mov     w12, 4
    str     x11, [x9]
    str     w12, [x9, spec_mp]
    str     w12, [x9, spec_max_mp]
    //double jab
    add     x9, x9, spec_moves_size
    add     x11, x11, spec_entry_size
    mov     w12, 4
    str     x11, [x9]
    str     w12, [x9, spec_mp]
    str     w12, [x9, spec_max_mp]

start_prompt: // Ask the player if they would like to start the game
    ldr     x0, =fmt_start_game
    bl      printf

    ldr     x0, =fmt_input_number
    ldr     x1, =choice
    bl      scanf
    bl      clear_input // clear input stream immediately after reading so that anything that did not get read does not cause the player to get caught in a loop.


    ldr     x14, =choice
    ldr     w19, [x14]
    cmp     w19, 2
    b.eq    end_program
    cmp     w19, 1
    mov     x0, x28
    b.eq    game_initialize
    ldr     x0, =start_prompt
    b.ne    invalid_input
game_initialize:
    //w19 = diffuculty (increases by 1 after upgrading)
    mov w19, 0
game_loop:
    mov w0, w19
    ldr x1, =enemy_struct
    bl generate_enemy

    ldr x0, =fmt_battle_start
    ldr x1, [x28, struct_name]
    ldr x2, =enemy_struct
    ldr x2, [x2, struct_name]
    bl printf

    mov x0, x28
    ldr x1, =enemy_struct
    bl battle_loop
    // TODO decide on how long the game goes on for. for now it repeats until you lose
    cmp w0, 1
    b.ne game_over
game_continue_prompt: // Asks the player if they would like to continue battling or would like to end their run.
    ldr     x0, =fmt_continue_game_prompt
    bl      printf
    ldr     x0, =fmt_input_number
    ldr     x1, =choice
    bl      scanf
    bl      clear_input
    ldr     x14, =choice
    ldr     w0, [x14]
    cmp     w0, #2
    b.eq    game_quit
    cmp     w0, #1
    b.eq    game_continue
    ldr     x0, =game_continue_prompt
    b       invalid_input
game_continue:
    ldr     x0, =fmt_continue_game
    bl      printf
    mov     x0, x28
    bl      upgrade
    add     w19, w19, 1
    b        game_loop
game_over:
    ldr x0, =fmt_game_over
    ldr x1, [x28, struct_name]
    bl printf
    b end_program
game_quit: // Todo: maybe add final stats when the player ends?
    ldr x0, =fmt_game_quit
    bl printf
end_program:
    ldp     fp, lr, [sp], main_dealloc
    ret
//end of main

// Commonly used print statements condensed into a label for easier calling
print_break: // just to make it quicker to print break
    stp     fp, lr, [sp, -16]!
    mov     fp, sp
    ldr     x0, =fmt_break
    bl      printf
    ldp     fp, lr, [sp], 16
    mov     w0, 0
    ret

invalid_input: // This function expects a label to jump to after printing the message. 
    stp     x29, x30, [sp, -32]!
    str     x0, [sp,16]
    ldr     x0, =fmt_invalid_input
    bl      printf
    ldr     x0, [sp,16]
    ldp     x29, x30, [sp], 32
    br      x0
// The code for the clear_input function was taken from the aarch64 playground example program "Data Structures Visualizer"
clear_input:
    stp     x29, x30, [sp, -16]!
    mov     x29, sp
clear_input_loop:
    bl      getchar
    cmp     w0, '\n'
    b.eq    clear_input_done
    cmp     w1, -1
    b.ne    clear_input_loop

clear_input_done:
    ldp     x29, x30, [sp], #16
    mov     w0, 0
    ret
// Function for printing ascii art lines. Input: x0 is address of array containing pointers to ascii strings, x1 is number of lines to print 
print_ascii_art:
    stp     x29, x30, [sp, -48]!
    mov     x29, x30
    str     x19, [sp,16]
    str     x20, [sp,24]
    str     x21, [sp,32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, 0
print_ascii_art_loop:
    cmp     x21, x20
    b.ge    print_ascii_art_done
    ldr     x0, [x19, x21, lsl 3]
    bl      printf
    add     x21, x21, 1
    b       print_ascii_art_loop
    
print_ascii_art_done:
    ldr     x19, [sp,16]
    ldr     x20, [sp,24]
    ldr     x21, [sp,32]
    ldp     x29, x30, [sp], 48
    mov     w0, 0
    ret    

    generate_enemy_alloc = -32
    generate_enemy_dealloc = -generate_enemy_alloc 
//w0 = difficulty int, x1 = enemy struct location
//does not return anything
generate_enemy:
    stp     fp, lr, [sp, generate_enemy_alloc]!
    mov     fp, sp
    str     x19, [fp, 16]
    str     x20, [fp, 24]

    mov     x19, x1
    add     x20, x0, 1 // Store difficulty +1 to make the mod math work
    // Base enemy stats are selected first, then each stat is increased/decreased by a random ammount
    
    bl      random
    mov     x3, x20
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod(difficulty+1)
    sub     x0, x0, x2              // x0 = rand num from 0-difficulty

    mov     w1, #100              //  health points, initially hp=max_hp
    mov     w2, 3                   // Health points will be increased by a multiple of three (I chose this arbitrarily) random*3
    mul     w0, w0, w2
    add     w1, w1, w0 

    str     w1, [x19, struct_hp]
    str     w1, [x19, struct_max_hp]

    bl      random
    mov     x3, x20
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod(difficulty+1)
    sub     x0, x0, x2              // x0 = rand num from 0-difficulty

    mov     w1, #5                  //  attack
    add     w1, w1, w0              // Attack will increased by random*1
    str     w1, [x19, struct_att]

    bl      random
    mov     x3, x20                 // defense scales approximately half as fast as other stats (again, arbitrarily)
    lsr     x3, x3, #1
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod((difficulty+1)/2)
    sub     x0, x0, x2              // x0 = rand num from 0-difficulty

    mov     w1, #2                  //  defense
    add     w1, w1, w0
    str     w1, [x19, struct_def]

    bl      random
    mov     x3, x20
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod(difficulty+1)
    sub     x0, x0, x2              // x0 = rand num from 0-difficulty
    mov     w1, #8                  //  speed
    add     w1, w1, w0
    str     w1, [x19, struct_spd]

    mov     w1, #0                  //  special attack  TODO unsure what value to store
    str     w1, [x19, struct_special_att]

    bl      random
    mov     x3, x20
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod(difficulty+1)
    sub     x0, x0, x2              // x0 = rand num from 0-difficulty
    mov     w1, #5
    add     w1, w1, w0
    str     w1, [x19, struct_heal]
// Choose a random name for the enemy from an array of names
    bl      random

    mov     x3, #4
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod 4
    sub     x0, x0, x2              // x0 = rand num from 0-3

    ldr     x7, =en_names
    mov     x1, #8                  // Size of an address in bytes
    mul     x0, x0, x1              // Offest in bytes from the beginning of the array of names
    add     x0, x0, x7
    ldr     x7, [x0]

    str     x7, [x19, struct_name]  

    ldr     x19, [fp, 16]
    ldr     x20, [fp, 24]
    ldp     fp, lr, [sp], generate_enemy_dealloc
    ret

// battle_loop(x0 = head of player struct, x0 = head of enemy struct) -> x0 = 0: player lost, 1: player won
battle_loop: // Runs the battle loop. Takes in fp to be able to call player and enemy values. Returns 1 if player wins, 0 if player loses
    stp     fp, lr, [sp, battle_alloc]!
    mov     fp, sp

    str     x19, [fp, #16]          // preserved registers
    str     x20, [fp, #24]          // only to be reverted when the battle has ended

    mov     x19, x0                 // x19 = head of player struct
    mov     x20, x1                 // x20 = head of enemy struct

    mov     x9, x0      // move fp from x0 to x9    
battle_loop_player:
player_prompt:
    // Will propt the player for hat action they would like to take during this turn.
    // Actions have a designated number. The user will input a number corosponding to the action they want to take.
    // Actions:
    // Attack
    // Heal
    // Special Move TODO

    ldr     x0, =fmt_player_options
    bl      printf                  // print options

    ldr     x0, =fmt_input_number
    ldr     x1, =choice
    bl      scanf                   // take player input for option
    bl      clear_input
    ldr     x0, =choice             //  load input
    ldr     w0, [x0]
    cmp     w0, 1                   // compare imput switch
    b.eq    player_attack           // 1:

    cmp     w0, 2
    b.eq    player_heal             // 2:

    cmp     w0, #3
    b.eq    player_special          // 3:

    // if skipped all other compares, we got an invalid input so reprompt player
    ldr     x0, =player_prompt
    b       invalid_input

player_attack:
    mov     x0, x19
    mov     x1, x20
    bl      attack_sr           // does attack
    cmp     x0, #1              // if enemy killed
    b.eq    battle_loop_won     // battle won
    bl      print_break
    b       battle_loop_enemy   // else enemy turn

player_heal:
    mov     x0, x19
    bl      heal_sr
    b       battle_loop_enemy

battle_loop_enemy:
    bl      random

    mov     x3, #101
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod 100
    sub     x0, x0, x2              // x0 = rand num from 0-100

    cmp     x0, #70                 // %70 chance for attack
    b.le    battle_loop_en_attack

    cmp     x0, #100                 // %20 chance for heal
    b.le    battle_loop_en_heal

    cmp     x0, #100              // %10 chance for special attack
    b.le    battle_loop_en_special

    b       battle_loop_enemy        // catch

battle_loop_en_attack:
    mov     x0, x20
    mov     x1, x19
    bl      attack_sr           // does attack
    cmp     x0, #1              // if player killed
    b.eq    battle_loop_lost    // battle lost
    b       battle_loop_player  // else player turn

battle_loop_en_heal:
    mov     x0, x20
    bl      heal_sr
    b       battle_loop_player

battle_loop_en_special:
    bl      random
    mov     x3, spec_count
    udiv    x2, x0, x3
    mul     x2, x2, x3          // math for mod spec_count
    sub     x0, x0, x2          // x0 = rand num from 0-5
    add     w0, w0, #1          // move number 1 to spec_count
    mov     x1, x20             // user = enemy
    mov     x2, x19             // target = player
    //bl      use_move
    cmp     x0, #1              // if player killed
    b.eq    battle_loop_lost
    b       battle_loop_player

battle_loop_won:
    mov     x0, #1
    ldr     x19, [fp, #16]          // restore preserved registers
    ldr     x20, [fp, #24]          
    ldp     fp, lr, [sp], battle_dealloc
    ret
battle_loop_lost:
    mov     x0, #0
    ldr     x19, [fp, #16]          // restore preserved registers
    ldr     x20, [fp, #24]          
    ldp     fp, lr, [sp], battle_dealloc
    ret


    .balign 4
    .global heal_sr
//This function will heal player or enemy should just pass where the struct is located to x0 
//x0 is the address of the player or enemeny begining struct
heal_sr:
    stp fp, lr, [sp, #-16]!
    ldr w1, [x0, struct_hp] //Current Health 
    ldr w2, [x0, struct_max_hp] //Maximum Health 
    ldr w3, [x0, struct_heal] //Heal power
    add w1, w1, w3 
    cmp w1, w2
    b.gt over_max
    str w1, [x0, struct_hp]
    b print_heal
over_max:
    str w2, [x0, struct_hp]
print_heal:
    ldr x1,  [x0, struct_name]
    ldr w2,  [x0, struct_hp]
    ldr w3,  [x0, struct_max_hp]
    ldr x0, =fmt_heal
    bl printf 
    ldp fp, lr, [sp], 16
    RET                



player_special: 
/*
Idea is to iterate through the array and print the special moves in order, need to have a function for each move. 
Then let the player choose
*/

//special attacks 
    mov     x0, x19
    mov     x1, x20
    bl      special_sr          // shows the move menu and uses the chosen move
    cmp     x0, #1              // 1: enemy killed
    b.eq    battle_loop_won
    cmp     x0, #2              // 2: player picked "Back", let them choose another action
    b.eq    player_prompt
    b       battle_loop_enemy   // 0: enemy still alive, enemy's turn

//args: x0: player struct pointer
// This function handles the
begin_battle:
    stp fp, lr, [sp, -16]!
    bl  battle_loop
    ldp fp, lr, [sp], 16
    ret
    


//Get a random 64 bit number, stores x1 and x2 and x8 incase system call will over write these 
//Number is stored in x0 
//Maybe add in error checking in case
random:
    STP X1, X2, [SP, #-32]!
    STR X8, [SP, #16]
    MOV x8, #278
    //Where the random number will be stored    
    ADD X0, SP, #24
    MOV X1, #8
    MOV X2, #0    
    SVC #0
    LDR X0, [SP, #24]

    LDR X8, [SP, #16]
    LDP X1, X2, [SP], #32
    RET



    .balign 4
    .global special_sr
// special_sr(x0 = player struct, x1 = enemy struct)
//return: 0 if enemy alive, 1 if enemy dead, 2 if cancelled
special_sr:
    stp     fp, lr, [sp, special_sr_alloc]!
    mov     fp, sp
    stp     x19, x20, [fp, special_sr_reg1]
    str     x21, [fp, special_sr_reg2]
    mov     x19, x0
    mov     x20, x1
    //unsigned int index
    mov     w21, 0
    //print list
special_sr_loop:
    ldr x0, =fmt_player_special
    add w1, w21, 1
    ldr x2, =spec_moves
    //gets pointer to spec_table from spec_moves list. (size of table element = 16)
    lsl w5, w21, 4
    add x2, x2, w5, uxtw
    ldr w3, [x2, spec_mp]
    ldr w4, [x2, spec_max_mp]
    cmp w4, 0 //this should be 0 if there is no spell in that slot
    b.eq special_sr_empty_slot
    ldr x2, [x2] //this gets the element in the table
    ldr x2, [x2] //this gets the string from the element
    bl printf
    b special_sr_loop_skip
special_sr_empty_slot:
    ldr x0, =fmt_spec_empty
    bl printf
special_sr_loop_skip: // if printing is skipped if null
    add x21, x21, 1
    cmp x21, 4
    b.lt special_sr_loop
    ldr x0, =fmt_player_skip_special
    bl printf
    //get input
special_sr_input:
    ldr x0, =fmt_input_number
    add x1, fp, 40
    bl scanf
    bl clear_input
    ldr w21, [fp, 40]
    //check if input is 5
    cmp w21, 5                      // 5 = go back 
    mov x0, 2
    b.eq special_sr_ret
    //check if input is valid
    ldr x0, =special_sr_input
    b.gt invalid_input
    cmp w21, 0
    b.le invalid_input
    //check if special move has mp
    ldr x2, =spec_moves
    sub w21, w21, 1
    lsl w21, w21, 4
    add x2, x2, w21, uxtw //sp now points to the used move on spec_moves
    ldr w21, [x2, spec_mp]
    cmp w21, 0
    b.eq invalid_input
    //-1 mp then use move
    sub w21, w21, 1
    str w21, [x2, spec_mp]
    ldr x21, [x2] //go to the spell on the spell table
    ldr x21, [x21, spec_e_func] //get special move function pointer from table
    mov x0, x19     // x0 = player struct
    mov x1, x20     // x1 = enemy struct
    blr x21
    //return whatever x0 happens to be (should be set by the special funciton)
special_sr_ret:
    ldp     x19, x20, [fp, special_sr_reg1]
    ldr     x21, [fp, special_sr_reg2]
    ldp     fp, lr, [sp], attack_sr_dealloc
    ret

//Should have special upgrades and normal upgrades, normal upgrades will just 
//x0 is the address of the player or eneey begining struct 
//Gonna store all registers just in case 
//Generate (0-7) 3 bit random number 
upgrade:
    stp fp, lr, [sp, #-64]!
    stp x20, x21, [SP, #16]
    str x22, [sp, #32]
    str x23, [sp, #40]
    str x24, [sp, #48]
    str x25, [sp, #56]

    mov x20, x0 //struct now stored in x20 

    bl random
    ands    x2, x0, #3 //1 in 4 chances to seeing mochi
    b.eq up_mochi
    b no_mochi
up_mochi: 
    ldr x0, =fmt_upgrade_blocked
    bl printf
    mov x0, x20 //move struct back to x0 
    bl event //goes to time_functions
    b upend

no_mochi:
    ldr x0, =fmt_upgrade_get
    bl printf
    bl random
    ldr x8, =counter
    ldr x9, [x8]
    ubfx x1, x0, #0, #3    
    ubfx x2, x0, #3, #3    
    ubfx x3, x0, #6, #3    
    ubfx x4, x0, #9, #3
    mul x1, x9,x1
    mul x2, x9,x2
    mul x3, x9,x3
    mul x4, x9,x4
    mov x22, x1
    mov x23, x2
    mov x24, x3
    mov x25, x4
    add x9, x9, #5
    str x9, [x8]
upprint: 
    ldr x0, =fmt_player_upgrade_standard
    mov x1, x22
    mov x2, x23
    mov x3, x24
    mov x4, x25
    bl printf
    ldr     x0, =fmt_input_number
    ldr     x1, =choice
    bl scanf
    bl clear_input
    ldr x1, =choice
    ldr w1, [x1]
    cmp x1, #1
    b.eq uphp
    cmp x1, #2
    b.eq upatt
    cmp x1, #3
    b.eq updef
    cmp x1, #4
    b.eq upspeed
    b upinvalid
uphp:
    ldr w21, [x20,#20]
    add w21, w21, w22
    str w21, [x20, #20] 
    ldr x0, =fmt_player_upgrade_hp
    mov x1, x22
    bl printf
    b upend
upatt:
    ldr w21, [x20,#24]
    add w21, w21, w23
    str w21, [x20, #24] 
    ldr x0, =fmt_player_upgrade_hp
    mov x1, x23
    bl printf
    b upend
updef:
    ldr w21, [x20,#28]
    add w21, w21, w24
    str w21, [x20, #28] 
    ldr x0, =fmt_player_upgrade_hp
    mov x1, x24
    bl printf
    b upend
upspeed:
    ldr w21, [x20,#32]
    add w21, w21, w25
    str w21, [x20, #32] 
    ldr x0, =fmt_player_upgrade_hp
    mov x1, x25
    bl printf
    b upend
upinvalid:
    ldr x0, =fmt_invalid_input
    bl printf
    b upprint
upend: 
    ldr x25, [sp, #56]
    ldr x24, [sp, #48]
    ldr x23, [sp, #40]
    ldr x22, [sp, #32]
    ldp x20, x21, [SP, #16]
    ldp fp, lr, [sp], #64
    RET




// attack_sr(x0 = attacker struct address head, x1 = damage taker address head, x2 = multiplyer) -> x0 = 0: defender lived, 1: defender died
    .balign 4
    .global attack_sr
attack_sr:  // This function takes an attacker and damages a defender, will calculate for dodge chance baised off of defender speed
    stp     fp, lr, [sp, attack_sr_alloc]! // store label to jump to 
    mov     fp, sp

    str     x2, [fp, #16]   // store values to be preserved later
    str     x3, [fp, #24]
    str     x4, [fp, #32]
    str     x5, [fp, #40]

    mov     x5, x0                  // will be calling random. attacker address needs to be moved to make room for the return value
    bl      random

    mov     x3, #101
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod 100
    sub     x0, x0, x2              // x0 = rand num from 0-100

    ldr     w4, [x1, struct_spd]    // x4 = defender spd value
    cmp     w4, w0                  // if defender speed is > x0 
    b.ge    attack_sr_miss          // attacker missed

    ldr     w2, [x5, struct_att]    // x2 = attacker att value
    ldr     w3, [x1, struct_hp]     // x3 = defender hp value
    
    subs    w3, w3, w2              // deal damage
    str     w3, [x1, struct_hp]     // store hp

    cmp     w3, #0                  
    b.le    attack_sr_deffender_died// defender died
    
    ldr     x0, =fmt_damage_taken
    ldr     x2, [x1, struct_name]     // print who got damaged, and their current hp
    ldr     w3, [x1, struct_hp]
    ldr     w4, [x1, struct_max_hp]
    ldr     x1, [x1, struct_name]
    bl      printf

    mov     x0, #0                  // defender lived
    b       attack_sr_ret           // ret

attack_sr_deffender_died:
    ldr     x0, =fmt_damage_taken
    ldr     x2, [x1, struct_name]
    mov     w3, #0                  // 0 hp
    str     w3, [x1, struct_hp]     // store hp as 0
    ldr     w4, [x1, struct_max_hp]
    ldr     x1, [x1, struct_name]
    bl      printf
    mov     x0, #1                  // ret value 1

    b       attack_sr_ret

attack_sr_miss:
    ldr     x0, =fmt_dodge_success
    ldr     x1, [x1, struct_name]   // print attack missed
    bl      printf

    mov     x0, #0                  // no one took damage, no one died
    b       attack_sr_ret

attack_sr_ret:
    ldr     x2, [fp, #16]   // load values to be preserved now
    ldr     x3, [fp, #24]
    ldr     x4, [fp, #32]
    ldr     x5, [fp, #40]

    ldp     fp, lr, [sp], attack_sr_dealloc
    ret

/* 
    Special move functions:
    all of these recive: x0 = pointer to spell user. x1 = pointer to spell target (note that heal spell still targets enemy)
    return: int w0 (0 if enemy lives, 1 if enemy is dead)
*/

.balign 4
.global move_heavy_strike
//  move_heavy_strike(x0 = player struct, x1 = enemy struct) -> x0 = 0: enemy lived, 1: enemy died
move_heavy_strike:
    stp     fp, lr, [sp, #-48]!
    mov     fp, sp
    
    str     x0, [fp, #16]   // save player struct pointer
    str     x1, [fp, #24]   // save enemy struct pointer

    bl      random

    mov     x3, #100
    udiv    x2, x0, x3          
    mul     x2, x2, x3              // math for mod 100
    sub     x0, x0, x2              // x0 = rand num from 0-100

    cmp     w0, heavy_strike_miss_chance
    b.lt    move_heavy_strike_miss  // if random percent is less than miss chance, ret.

    ldr     x0, [fp, #16]   // load player struct pointer
    ldr     x1, [fp, #24]   // load enemy struct pointer

    ldr     w2, [x0, struct_att]    // get original attack value
    str     w2, [fp, #32]  // save original attack value
    
    mov     w3, #2
    mul     w2, w2, w3      // double damage
    str     w2, [x0, struct_att]    // store it in player stat teporarily

    bl      attack_sr       // do attack

    ldr     x1, [fp, #16]   // load player struct pointer
    ldr     w2, [fp, #32]
    str     w2, [x1, struct_att]    // save original attack value to struct
                                    // x0 never changed after attack_sr
    b       move_heavy_strike_ret
move_heavy_strike_miss:
    ldr     x1, [fp, #24]   // load enemy struct pointer

    ldr     x0, =fmt_dodge_success
    ldr     x1, [x1, struct_name]   // print attack missed
    bl      printf
    mov     x0, #0                  // enemy dodged and didnt fall
    b       move_heavy_strike_ret
move_heavy_strike_ret:
    ldp     fp, lr, [sp], #48
    ret

//  helpers used by Fireball, Life Drain, Double Jab and Reckless Charge
deal_damage_alloc = -(16 + 16) & -16
deal_damage_dealloc = -deal_damage_alloc
deal_damage:
    stp     fp, lr, [sp, deal_damage_alloc]!
    mov     fp, sp
    stp     x19, x20, [fp, 16]
    mov     x19, x0
    ldr     w2, [x19, struct_hp]
    subs    w2, w2, w1
    csel    w2, w2, wzr, gt
    str     w2, [x19, struct_hp]
    cmp     w2, #0
    cset    w20, eq
    ldr     x0, =fmt_damage_taken
    ldr     x1, [x19, struct_name]
    mov     x2, x1
    ldr     w3, [x19, struct_hp]
    ldr     w4, [x19, struct_max_hp]
    bl      printf
    mov     x0, x20
    ldp     x19, x20, [fp, 16]
    ldp     fp, lr, [sp], deal_damage_dealloc
    ret

restore_hp:
    stp     fp, lr, [sp, -16]!
    mov     fp, sp
    ldr     w2, [x0, struct_hp]
    ldr     w3, [x0, struct_max_hp]
    add     w2, w2, w1
    cmp     w2, w3
    csel    w2, w2, w3, le
    str     w2, [x0, struct_hp]
    ldr     x1, [x0, struct_name]
    ldr     x0, =fmt_heal
    bl      printf
    ldp     fp, lr, [sp], 16
    ret

rand_percent:
    stp     fp, lr, [sp, -16]!
    mov     fp, sp
    bl      random
    mov     x2, #100
    udiv    x1, x0, x2
    msub    x0, x1, x2, x0
    ldp     fp, lr, [sp], 16
    ret

print_used:
    stp     fp, lr, [sp, -16]!
    mov     fp, sp
    mov     x2, x1
    ldr     x1, [x0, struct_name]
    ldr     x0, =fmt_spec_used
    bl      printf
    ldp     fp, lr, [sp], 16
    ret

move_fireball: // fireball: attack + special attack damage, can't miss
    stp     fp, lr, [sp, move_alloc]!
    mov     fp, sp
    stp     x19, x20, [fp, 16]
    str     x21, [fp, 32]
    mov     x19, x0
    mov     x20, x1

    ldr     x1, =spec_name2
    bl      print_used

    ldr     w1, [x19, struct_att]
    ldr     w2, [x19, struct_special_att]
    add     w1, w1, w2              // damage = attack + special attack
    mov     x0, x20
    bl      deal_damage
    b       move_ret

move_life_drain: // life drain: attack + special attack damage, heals the user for half of it
    stp     fp, lr, [sp, move_alloc]!
    mov     fp, sp
    stp     x19, x20, [fp, 16]
    str     x21, [fp, 32]
    mov     x19, x0
    mov     x20, x1

    ldr     x1, =spec_name3
    bl      print_used

    ldr     w1, [x19, struct_att]
    ldr     w2, [x19, struct_special_att]
    add     w1, w1, w2              // damage = attack + special attack
    mov     x0, x20
    bl      deal_damage
    mov     x21, x0                 // remember if the target died

    ldr     w1, [x19, struct_att]
    ldr     w2, [x19, struct_special_att]
    add     w1, w1, w2
    lsr     w1, w1, #1              // heal = damage / 2
    mov     x0, x19
    bl      restore_hp

    mov     x0, x21
    b       move_ret

move_second_wind:
    stp    fp, lr, [sp, #-32]!
    mov    fp, sp         // saves below overwrote special_sr's x19/x20
    str    x0, [fp, #16]  // save player struct pointer
    ldr    w1, [x0, struct_heal] // get heal value
    str    w1, [fp, #24]  // save heal value

    ldr    w2, [x0, struct_max_hp] // get max hp
    mov    w3, #3
    udiv   w2, w2, w3 // max hp / 3
    str    w2, [x0, struct_heal] // set heal value to max hp / 3

    bl     heal_sr // heal player

    ldr    x0, [fp, #16]  // restore player struct pointer
    ldr    w1, [fp, #24]  // restore original heal value
    str    w1, [x0, struct_heal] // restore original heal value
    
    mov    x0, #0         // healing never kills the enemy
    ldp    fp, lr, [sp], #32
    ret

move_double_jab: // double dab: two hits of attack damage, each has jab_miss_chance % chance to miss
    stp     fp, lr, [sp, move_alloc]!
    mov     fp, sp
    stp     x19, x20, [fp, 16]
    str     x21, [fp, 32]
    mov     x19, x0
    mov     x20, x1

    ldr     x1, =spec_name5
    bl      print_used

    mov     x21, #2                 // number of hits
double_jab_loop:
    bl      rand_percent
    cmp     x0, jab_miss_chance
    b.ge    double_jab_hit
    ldr     x0, =fmt_spec_missed
    bl      printf
    b       double_jab_next
double_jab_hit:
    ldr     w1, [x19, struct_att]
    mov     x0, x20
    bl      deal_damage
    cbnz    x0, move_ret            // target died, stop hitting
double_jab_next:
    subs    x21, x21, #1
    b.ne    double_jab_loop
    mov     x0, #0
    b       move_ret

move_reckless_charge:  // reckless charge: 3x attack damage, user takes 1/4 of that as recoil (can't go below 1 hp)
    stp     fp, lr, [sp, move_alloc]!
    mov     fp, sp
    stp     x19, x20, [fp, 16]
    str     x21, [fp, 32]
    mov     x19, x0
    mov     x20, x1

    ldr     x1, =spec_name6
    bl      print_used

    ldr     w1, [x19, struct_att]
    mov     w2, #3
    mul     w1, w1, w2              // damage = 3 * attack
    mov     x0, x20
    bl      deal_damage
    mov     x21, x0                 // remember if the target died

    ldr     w1, [x19, struct_att]
    mov     w2, #3
    mul     w1, w1, w2
    lsr     w1, w1, #2              // recoil = damage / 4
    ldr     w3, [x19, struct_hp]
    subs    w3, w3, w1
    mov     w2, #1
    csel    w3, w3, w2, gt          // if hp would drop to 0 or below, leave it at 1
    str     w3, [x19, struct_hp]

    ldr     x0, =fmt_spec_recoil    // "%s is hurt by recoil! %s is now at %d/%d HP"
    ldr     x1, [x19, struct_name]
    mov     x2, x1
    ldr     w4, [x19, struct_max_hp]
    bl      printf

    mov     x0, x21
    b       move_ret

move_missed:
    ldr     x0, =fmt_spec_missed
    bl      printf
    mov     x0, #0                  // missed, target is alive
move_ret:
    ldp     x19, x20, [fp, 16]
    ldr     x21, [fp, 32]
    ldp     fp, lr, [sp], move_dealloc
    ret
    