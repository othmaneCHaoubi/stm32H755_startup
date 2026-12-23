@ startup file for the stm32H755 

.syntax unified @ precise to the assembler to use unified assembly language
.cpu cortex-m7
.thumb 


@ supply power configuration 

.equ SMPS ,1
.equ LDO ,0 @ the stm32H755 nucleo board support the SMPS configuration only

@Base addresses 

.equ pwr_base_T, 0x5802
.equ pwr_base_D, 0x4800

@registers offsets 

.equ PWR_CR3, 0x00C
.equ PWR_CSR1, 0x004



@vector table 

.section .isr_vector,"a",%progbits
.type vector_table,%object

vector_table:
.word stack
.word Reset_Handler

.word  NMI_Handler
.word  HardFault_Handler
.word  MemManage_Handler
.word  BusFault_Handler
.word  UsageFault_Handler
.word  0
.word  0
.word  0
.word  0
.word  SVC_Handler
.word  DebugMon_Handler
.word  0
.word  PendSV_Handler
.word  SysTick_Handler


.weak Reset_Handler
.thumb_set Reset_Handler,Default_Handler

.weak NMI_Handler
.thumb_set NMI_Handler,Default_Handler

.weak HardFault_Handler
.thumb_set HardFault_Handler,Default_Handler

.weak MemManage_Handler
.thumb_set MemManage_Handler,Default_Handler

.weak BusFault_Handler
.thumb_set BusFault_Handler,Default_Handler

.weak UsageFault_Handler
.thumb_set UsageFault_Handler,Default_Handler

.weak SVC_Handler
.thumb_set SVC_Handler,Default_Handler

.weak DebugMon_Handler
.thumb_set DebugMon_Handler,Default_Handler

.weak PendSV_Handler
.thumb_set PendSV_Handler,Default_Handler

.weak SysTick_Handler
.thumb_set SysTick_Handler,Default_Handler



@ Default handler 

.section Default_Hanlder,"ax",%progbits
.type Default_Handler,%function

Default_Hanlder:

infinite_loop:
b infinite_loop




@ Reset_Handler

.section Reset_Handler,"ax",%progbits
.type Reset_Handler , %function

Reset_Handler: 


@ configure supply configuration 
configure_supply:
 

movw r0,#pwr_base_D 
movt r0,#pwr_base_T
ldr r1, [r0, #PWR_CR3]

.if (SMPS == 1) && (LDO == 0)
    bic r1, r1, #(1<<1)
.else
    .error "Unsupported power supply configuration on stm32H755"
.endif

str r1,[r0,#PWR_CR3]

wait_voltage_level:
ldr r1, [r0,#PWR_CSR1]
tst r1,#(1<<13)
beq wait_voltage_level

