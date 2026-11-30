#include "drivers/framebuffer.h"

int sum_of_three(int arg1, int arg2, int arg3)
{
    return arg1 + arg2 + arg3;
}

int multiply(int a, int b)
{
    return a * b;
}

int max_of_two(int a, int b)
{
    return (a > b) ? a : b;
}

void kmain(void)
{
    fb_set_color(FB_WHITE, FB_BLACK);
    fb_clear();

    /* Header banner at (0, 0) */
    fb_set_color(FB_LIGHT_CYAN, FB_BLUE);
    fb_print("  UWE Operating Systems - Tiny OS Framebuffer Driver (Task 3)  \n\n");

    /* Display Task 2 function results on screen */
    fb_set_color(FB_LIGHT_GREEN, FB_BLACK);
    fb_print("Task 2 C Function Verification:\n");

    fb_set_color(FB_WHITE, FB_BLACK);
    fb_print("  sum_of_three(1, 2, 3) = ");
    fb_print_dec(sum_of_three(1, 2, 3));
    fb_print("\n");

    fb_print("  multiply(4, 5)        = ");
    fb_print_dec(multiply(4, 5));
    fb_print("\n");

    fb_print("  max_of_two(15, 42)    = ");
    fb_print_dec(max_of_two(15, 42));
    fb_print("\n\n");

    /* Hex and negative decimal test */
    fb_set_color(FB_LIGHT_BROWN, FB_BLACK);
    fb_print("Hex & Signed Output Test:\n");
    fb_set_color(FB_WHITE, FB_BLACK);
    fb_print("  Magic Number: ");
    fb_print_hex(0xCAFEBABE);
    fb_print(" | Signed Negative: ");
    fb_print_dec(-2026);
    fb_print("\n");

    /* 2D cursor positioning test at (10, 14) */
    fb_move(10, 14);
    fb_set_color(FB_BLACK, FB_LIGHT_GREEN);
    fb_print(" Positioned via fb_move(10, 14) ");

    /* Final cursor position at (0, 17) */
    fb_set_color(FB_LIGHT_GREY, FB_BLACK);
    fb_move(0, 17);
    fb_print("Cursor active at (0, 17). Ready for input...");
}