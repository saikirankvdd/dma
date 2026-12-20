#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xil_io.h"
#include "sleep.h"

#define BRAM_BASE       XPAR_AXI_BRAM_CTRL_0_BASEADDR
#define GPIO_BASE       XPAR_AXI_GPIO_0_BASEADDR
#define DMA_BASE        XPAR_DMA_AXI32_BD_WRAP_0_BASEADDR

#define SRC_ADDR        (BRAM_BASE + 0x0100U)
#define DST_ADDR        (BRAM_BASE + 0x0200U)
#define NUM_WORDS       8U
#define XFER_BYTES      (NUM_WORDS * 4U)

int main(void)
{
    u32 i;
    u32 timeout = 1000000U;
    u32 raw_stat = 0U;
    u32 idle_reg = 0U;
    u32 ch_active = 0U;
    int errors = 0;

    init_platform();

    xil_printf("\r\n========================================\r\n");
    xil_printf(" ZEDBOARD 32-BIT AXI DMA HARDWARE TEST\r\n");
    xil_printf("========================================\r\n");
    xil_printf("BRAM Base : 0x%08x\r\n", (unsigned int)BRAM_BASE);
    xil_printf("DMA  Base : 0x%08x\r\n", (unsigned int)DMA_BASE);
    xil_printf("GPIO Base : 0x%08x\r\n", (unsigned int)GPIO_BASE);

    /* Ensure AXI GPIO is output and clear PASS/FAIL LEDs (LD6, LD7) */
    Xil_Out32(GPIO_BASE + 0x04U, 0x00000000U);
    Xil_Out32(GPIO_BASE + 0x00U, 0x00000000U);

    /* 1. Initialize source BRAM and clear destination BRAM */
    for (i = 0U; i < NUM_WORDS; i++) {
        Xil_Out32(SRC_ADDR + (i * 4U), 0xCAFE0000U + i);
        Xil_Out32(DST_ADDR + (i * 4U), 0x00000000U);
    }
    xil_printf("BRAM initialized: SRC=0x%08x -> DST=0x%08x (%u bytes)\r\n",
               (unsigned int)SRC_ADDR, (unsigned int)DST_ADDR, (unsigned int)XFER_BYTES);

    /* Clear any stale channel 0 interrupts */
    Xil_Out32(DMA_BASE + 0x00A4U, 0xFFFFFFFFU);

    /* 2. Configure DMA Channel 0 static & command registers */
    Xil_Out32(DMA_BASE + 0x0010U, 0x82010010U); /* STATIC_LINE0 */
    Xil_Out32(DMA_BASE + 0x0014U, 0x82010010U); /* STATIC_LINE1 */
    Xil_Out32(DMA_BASE + 0x0018U, 0x00010000U); /* STATIC_LINE2 (joint mode) */

    Xil_Out32(DMA_BASE + 0x0000U, SRC_ADDR);    /* CMD_LINE0: RD_START_ADDR */
    Xil_Out32(DMA_BASE + 0x0004U, DST_ADDR);    /* CMD_LINE1: WR_START_ADDR */
    Xil_Out32(DMA_BASE + 0x0008U, XFER_BYTES);  /* CMD_LINE2: BUFF_SIZE */
    Xil_Out32(DMA_BASE + 0x000CU, 0x00000003U); /* CMD_LINE3: SET_INT + LAST */

    /* 3. Enable & start Channel 0 + Core 0 */
    Xil_Out32(DMA_BASE + 0x0040U, 0x00000001U); /* CH_ENABLE */
    Xil_Out32(DMA_BASE + 0x0044U, 0x00000001U); /* CH_START */
    Xil_Out32(DMA_BASE + 0x1048U, 0x00000001U); /* CORE0_START */
    xil_printf("DMA transfer started...\r\n");

    /* 4. Poll until channel 0 interrupt fires and core 0 returns idle */
    while (timeout > 0U) {
        raw_stat  = Xil_In32(DMA_BASE + 0x00A0U); /* INT_RAWSTAT */
        idle_reg  = Xil_In32(DMA_BASE + 0x10D0U); /* IDLE */
        ch_active = Xil_In32(DMA_BASE + 0x0048U); /* CH_ACTIVE */
        if ((raw_stat != 0U) && ((idle_reg & 0x1U) != 0U) && ((ch_active & 0x3U) == 0U)) {
            break;
        }
        usleep(1);
        timeout--;
    }

    xil_printf("DMA status: IDLE=0x%08x CH_ACTIVE=0x%08x INT_RAWSTAT=0x%08x\r\n",
               (unsigned int)idle_reg, (unsigned int)ch_active, (unsigned int)raw_stat);

    if (timeout == 0U) {
        xil_printf("ERROR: DMA transfer timed out!\r\n");
        errors++;
    }
    if (raw_stat != 0x00000001U) {
        xil_printf("ERROR: Unexpected DMA interrupt status (expected 0x00000001)\r\n",
                   (unsigned int)raw_stat);
        errors++;
    }

    /* 5. Verify destination BRAM words */
    xil_printf("\r\n--- DESTINATION BRAM CHECK ---\r\n");
    for (i = 0U; i < NUM_WORDS; i++) {
        u32 actual   = Xil_In32(DST_ADDR + (i * 4U));
        u32 expected = 0xCAFE0000U + i;
        xil_printf("Word %u (0x%08x): Actual=0x%08x Expected=0x%08x\r\n",
                   (unsigned int)i, (unsigned int)(DST_ADDR + (i * 4U)),
                   (unsigned int)actual, (unsigned int)expected);
        if (actual != expected) {
            errors++;
        }
    }

    xil_printf("========================================\r\n");
    if (errors == 0) {
        xil_printf("TEST PASSED\r\n");
        Xil_Out32(GPIO_BASE + 0x00U, 0x00000001U); /* LD6 ON (PASS) */
    } else {
        xil_printf("TEST FAILED (%d errors)\r\n", errors);
        Xil_Out32(GPIO_BASE + 0x00U, 0x00000002U); /* LD7 ON (FAIL) */
    }
    xil_printf("========================================\r\n");

    cleanup_platform();
    return 0;
}