prépa_float_to_str:
    li t0,-1023456789    # t0="nombre entier"
    fcvt.d.w fa0,t0     # fa0="nombre entier"
    li t0,100           # t0="nb après vir"
    fcvt.d.w fa1,t0     # fa0="nb après vir"
    fdiv.d fa2,fa0,fa1  # fa2="nb avec vir"
#       préparation du nombre a convertire en str
    li t2,10            # t0="10"
    fcvt.d.w fa1,t2     # fa1="10"
    li t0,0             # t0="conteur nb après vir"
    fcvt.d.w fs0,t0     # fs0="0"
    flt.d t1,fa2,fs0
    li s10,0
    beq zero,t1,nb_virgule
    li s10,-1
    fcvt.d.w ft0,s10
    fmul.d fa2,fa2,ft0
    j nb_virgule
nb_virgule:
    fcvt.w.d t3,fa2     # t3="arrondit de fa2"
    fcvt.d.w ft0,t3     # ft0="arrondit de fa2"
    feq.d t3,fa2,ft0    # t3="fa2 entier ou non"
    beq t3,zero,nb_virgule_test    # nb_virgule_test="add 1 to nb after vir"
    j from_float
nb_virgule_test:
    addi t0,t0,1      
    fmul.d fa2,fa2,fa1  # mul par 10
    j nb_virgule        # recomence
from_float:
    mv s1,t0            # s1="nb après vir"
    li t3,0             # t3="conteur de chifre dans le nombre"
    fadd.d fa3,fa2,fs0  # fa3="copie de fa2 pour modif"
    li t0,1             # t0="1"
    fcvt.d.w ft0,t0     # ft0="1"
    call nb_ch          # compt les caractères
    addi s0,t3,1        # s0="nombre de chifre +1 (la virgule)"
    li t0,-1            # t0="-1"
    mul s1,s1,t0        # s1="-nb chifre après la virgule"
    add s1,s1,s0        # s1="nb de chifre avant la virgule"
    bne s1,s0,to_str     # si nombre de chifre avant la virgule != nb de chifre va a to_str 
    addi s0,s0,1        # sinon s0="nombre de chifre +1 (la virgule) +1 (zero après la virgule)"
    fmul.d fa2,fa2,fa1  # mul fa2 par 10 pour avoir un zero a la fin
    j to_str

to_str:
    li t5,-1            # t5="-1"
    mul t0,s0,t5        # mets t0="-s0"
    add sp, sp,t0       # Réserve t0 octets pour le nombre de caractère néssaisaire
    addi sp,sp,-1       # réserve 1 octets pour le \0 final
    add t4,sp,s0        # t4="Adresse de fin de la chaîne"
    flt.d t0,fa2,fs0
    call na             # converti un Nombre en Ascii
    addi a0,t4,1        # adresse du début de la chaine
    call is_neg
    add t4,sp,s0        # adresse de la fin de la chaine
    sb zero, 1(t4)      # ajoute le \0 final
    li a7,4             # prépare l'afichage de la chaine
    ecall               # affiche la chaine
    j Cstop              # arrette le scripte

is_neg:
    beq zero,s10,exit
    addi a0,t4,0        # adresse du début de la chaine
    li t0,45
    sb t0,0(a0)
    j nb_ch

nb_ch:
    fdiv.d fa3,fa3,fa1  # divise fa3 par 10
    flt.d t4,fa3,ft0    # t4="0 sinon 1 si fa3 inf a 1"
    addi t3,t3,1        # t3+=1
    beq t4,zero,nb_ch   # si le nombre et sup a ou = a 1 recomencer
    ret                 # quiter la boucle
na:
    mul sp,sp,t5        # met sp="-sp"
    add t6,sp,t4        # met t6="dif de sp et de t4"
    mul sp,sp,t5        # et sp="sp"
    beq s1,t6,ad_point  # verifit si il faut ajouter un point
    fcvt.w.d t6,fa2     # arondit t6"aronndit du nombre a convertir"
    rem t3,t6,t2        # t3="recupère le chifre des unité"
    mul t3,t3,t5        # t3="-chifre des unité"
    add t6,t6,t3        # t6="aronndit du nombre a convertir -chifre des unites"
    mul t3,t3,t5        # t3="chifre des unité"
    addi t3,t3,48       # t3="str du chifre ascii des unité"
    sb t3,0(t4)         # ajoute t3 a dans la ram
    fcvt.d.w fa2,t6     # fa2="nb a converit sans le chifres des unités"
    addi t4,t4,-1       # t4="fin de l'adresse de la chaine décalé vers le début" 
    fdiv.d fa2,fa2,fa1  # fa2="nb a convertir div par 10 sans décimal"
    bne t4,sp,na        # si t4 n'est pas au début de la chaine alors recomencer
    ret                 # arrete la boucle
ad_point:
    li t0,46            # t0="valeurs ascii du caractère du point"
    sb t0,0(t4)         # ajoute le point
    addi t4,t4,-1       # décal t4
    j na                # continue la boucle

exit:				#sorte d'une boucle et va a l'adresse de retour
	ret

Cstop:
