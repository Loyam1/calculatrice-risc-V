.data
bienvenue: .asciz "\nbienvenue dans le programme calculatrice en risc-v créer par Loyam (V2)\ntu peux entrer des nombress décimaux de type x(+-*/^)y avec x et y positif"
quel: .asciz "\n\tquel est ton calcul ?\t"
syntaxe: .asciz "erreur de syntaxe taper /help pour les commendes"
help: .asciz "/help"
MChelp: .asciz "/help : affiche cette aide\n/stop : arrette le programe\ntu peux entrer des nombress décimaux de type x(+-*/^)y avec x et y positif"
stop: .asciz "/stop"
#e==>/help	t==>/stop	i==>/historique		

.global main
.text

main:
	li s10,-1			# s10=-1
	addi sp,sp,-64		# réserve de la mémoir
	mv s11,sp
	fcvt.d.w fs0,zero	# fs0="0"
	la a0,bienvenue		# a0="text de bienvenue"
	call message		# appelle la fonction message
	addi a2,s11,12		# a2="début ram"
	call save_adresse	# appelle save adresse
	la a0,quel			# a0="text de quel"
	call message		# appelle la fonctin message
	call ecoute			# appelle la fonction ecoute
	mv s0,a0			# mets dans s0="nombres de l'utilisateur" le nombres de l'utilisateur au format ascci
	li t2,47			# t2="47"
	lb a2,0(s0)			# a2="premier caracter du nombres"
	beq a2,t2,commende	# si se caractère et un "/" c'est une commende a2="vide" t2="vide"
	li a0,0
	call sous_or_neg
    j nombres

nombres:
	addi a2,s11,8
	call save_adresse	# appelle save adresse
	addi s0,s11, 16
	addi a2,s11,4		#décalle l'adresse retour de 4 et l'enregistre dans a2
	call save_adresse	#appelle save_adresse
	li s2,0				# s2="priorité max"
	li s3,0
	li s4,0
    li a3,0             # a3="un conteur pour signe"
	li a4,1				# a4="valeur aiguillage vers max_priorité"
	li a5,1				# a5="valeur ajouter pour signe"
    call signe			# arg: a5,a4,a3,s0
	beq s2,zero,restart
# signe mette s2="priorité max"	s4="valeur ascii signe du signe qu'il faut calculer"	s3="position dans s0 du signe qu'il faut calculer"
    addi s1,a3,0            # s1="nb de caractère"
    sb zero,0(a7)	# a7="vide"
# balise sépare\\
	addi a3,s3,-1		# a3="position temp du start"
	li a4,0				# a4="valeur aiguillage vers exit"
	li a5,-1			# a5="valeur ajouter pour signe"
	call signe
	mv s5,a3            # s5="position du start"
	addi a3,s3,1		# a3="position du stop"
	li a5,1				# a5="valeur ajouter pour signe"
	call signe
    mv s6,a3            # s6="position du stop"
# balise sépare//
	mv a1,s5
	mv a2,s3
	li a0,0
	li a3,0
	li a5,1
    call converti       # arg: a1=start==>a2=stop s3,s5 résulta dans a0 a3="nb chifre après la virgule"
	mul a0,a0,a5
	fcvt.d.w fs1,a0     # fs1="nb 1"
	mul a3,a3,s10
	mv a1,a3
	li t0,10
	fcvt.d.w fa0,t0
	call exposant_prépa
	fmul.d fs1,fa1,fs1	# fs1="nb 1 décimal"
	mv a1,s3
	mv a2,s6
	li a0,0
	li a3,0
	li a5,1
    call converti     	# arg: a1=start==>a2=stop s4,s6 résulta dans a0 a3="nb chifre après la virgule"
	mul a0,a0,a5
	fcvt.d.w fs2,a0     # fa0="nb 2"
	mul a1,a3,s10
	li t0,10
	fcvt.d.w fa0,t0
	call exposant_prépa
	fmul.d fs2,fa1,fs2	# fs2="nb 2 décimal"
	j calcul

calcul:
	li t0,43
	beq t0,s4,addition
	li t0,95
	beq t0,s4,soustraction
	li t0,42
	beq t0,s4,multiplication
	li t0,47
	beq t0,s4,division
	li t0,94
	beq t0,s4,exposant

addition:			# additionne
	fadd.d fs3,fs1,fs2
	j prépa_float_to_str

soustraction:			#soustrais
	fcvt.d.w ft0,s10
	fmul.d fs2,fs2,ft0
	fadd.d fs3,fs1,fs2
	j prépa_float_to_str

multiplication:			#multiplie
	fmul.d fs3,fs1,fs2
	j prépa_float_to_str

division:			#divise si l'utilisateur le demende
	fdiv.d fs3,fs1,fs2	#divise
	j prépa_float_to_str

exposant:

	fadd.d fa0,fs0,fs1
	fcvt.w.d a1,fs2
	call exposant_prépa
	fadd.d fs3,fa1,fs0
	j prépa_float_to_str

exposant_prépa:			#met fa1 a fa0 a la puissance de a1
	li t0,1
	fcvt.d.w fa1,t0
	beq a1,zero,exit
	fadd.d fa1,fa0,fs0
	blt a1,zero,exposant_neg
	li a0,-1             # a0="l'inverse du signe de l'exposant"
	j exposant_calcul

exposant_neg:
	mul a1,a1,s10
	li a0,-1
	mv t3,ra
	call exposant_calcul
	mv ra,t3
	li a0,1
	fcvt.d.w ft1,a0
	fdiv.d fa1,ft1,fa1
	ret 
exposant_calcul:		# agr: a1: nb +/- du nombre de l'exposant et a0 l'inverse du signe de a1 résultat dans fa1
	add a1,a1,a0
	beq a1,zero,exit
	fmul.d fa1,fa1,fa0
	j exposant_calcul


converti:
	addi a1,a1,1
	beq a1,a2,exit
	add t0,s0,a1
	lb t0,0(t0)			# t0="caractère de s0"
	li t1,46			# t1="ascii du point"
	beq t0,t1,point		# compare le caractère avec selui du point
	li t1,45			# t1="ascii du moins"
	beq t0,t1,nb_neg		# compare le caractère avec selui du moins
	li t1,10			# t1="10"
	mul a0,a0,t1		# décale le nombre
	addi t0,t0,-48		# t0="str du chifre"
	add a0,a0,t0		# additionne se chifre et le nombre
	j converti			#recomence la boucle
	
point:					# point
	mul t0,a1,s10
	add t0,a2,t0
	addi a3,t0,-1		# a3="nb chifre après la virgule"
	j converti

nb_neg:
	li a5,-1
	j converti

signe:
	add a7,s0,a3
	lb a2,0(a7)				# a2="caractère de s0"
	li a0,10
	beq a0,a2,exit
	beqz a2,exit
	li t3,1
	li t2,43				# t2="valeur s'un signe math"
	beq a2,t2,aiguillage
	li t2,95
	beq a2,t2,aiguillage
	li t3,2
	li t2,42
	beq a2,t2,aiguillage
	li t2,47
	beq a2,t2,aiguillage
	li t3,3
	li t2,94
	beq a2,t2,aiguillage
	li t3,4
	li t2,41
	beq a2,t2,aiguillage
	add a3,a3,a5
	j signe

max_priorité:
    addi a3,a3,1
	bge s2, t3,signe
	addi a3,a3,-1
	mv s3,a3            # s3="position dans s0 du signe qu'il faut calculer"
    mv s4,a2            # s4="valeur ascii signe du signe"
	mv s2,t3			# s2="priorité max"
	addi a3,a3,1
	j signe

sous_or_neg:
	addi a0,a0,1
	add t3,s0,a0	# t2="s0 décalé de a0"
	lb a2,0(t3)
	beqz a2,exit
    li t2,45		# t2="valeur ascii du signe suposé du caractère ('-')"
    bne a2,t2,sous_or_neg
    lb a2,-1(t3)
	beqz a2,sous_or_neg
	li t2,40		# t2="valeur ascii du signe suposé du caractère ('(')"
	beq a2,t2,sous_or_neg
	j negatif

negatif:
	li t0,95
	sb t0,0(t3)
	j sous_or_neg
message:			# ecrit dans la console le text dans a0
	li a7,4
	ecall
	ret

ecoute:				# écoute le nombres de l'utilisateur avec 32 octet max et le sauvegarde dans a0
	addi a0, s11, 16	# laise 12o dans s11
	li a7,8			# a7="8"
	li a1,32		# a1="32 (octet max)"
	ecall			# a0="nombres de l'utilisateur"
	ret

save_adresse:		# sauvegarde l'adresse retour dans l'emplacement mémoir contenue dans a2
	sw ra,0(a2)
	ret

aiguillage:		# en fonction de la valleur dans a4 ne j au même label
	li t0,0		# t0="exit"
	beq t0,a4,exit
	li t0,1		# t0="max priorité"
	beq t0,a4,max_priorité
	li t0,2
	beq t0,a4,add_zero_end
	li t0,3
	beq t0,a4,next_operation
	li t0,4
	beq t0,a4,Cstop

commende:			#gère les commende
	la t0,help
	lb t0,2(t0)
	lb t1,2(s0)
	beq t1,t0,Chelp
	la t0,stop
	lb t0,2(t0)
	beq t1,t0,Cstop
	la a0,syntaxe
	call message
	j next_operation

Chelp:				#affiche le texte de help
	la a0,MChelp
	call message
	j next_operation

prépa_float_to_str:
    fadd.d fa2,fs3,fs0  # fa2="nb avec vir"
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
    j nb_virgule		# recomence

from_float:
	mv s9,s1
    mv s1,t0            # s1="nb après vir"
    li t3,0             # t3="conteur de chifre dans le nombre"
    fadd.d fa3,fa2,fs0  # fa3="copie de fa2 pour modif"
    li t0,1             # t0="1"
    fcvt.d.w ft0,t0     # ft0="1"
    call nb_ch          # compt les caractères
    addi s0,t3,1        # s0="nombre de chifre +1 (la virgule)"
    mul s1,s1,s10        # s1="-nb chifre après la virgule"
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
	li s10,-1
    add t4,sp,s0        # adresse de la fin de la chaine
    mv s8,t4
	sb zero, 1(t4)      # ajoute le \0 final
    j recopy_end              # arrette le scripte

is_neg:
    beq zero,s10,exit
    addi sp,sp,-1
    addi a0,t4,0        # adresse du début de la chaine
    li t0,45
    sb t0,0(a0)
    j nb_ch

nb_ch:
    flt.d t4,fa3,ft0    # t4="0 sinon 1 si fa3 inf a 1" @pause
    bne zero,t4,exit   # si le nombre et sup a ou = a 1 recomencer
	addi t3,t3,1        # t3+=1
	fdiv.d fa3,fa3,fa1  # divise fa3 par 10
    j nb_ch                 # recomence la boucle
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

recopy_end:
	mv s7,t4			# s7="fause longueur de la chaine"
	mul t1,a0,s10
	add s7,s7,t1		
	addi s7,s7,1		# s7="longueur de la chaine"
	mul t2,s6,s10		# t0="adresse de début old end"
	add t1,s7,s5		# t1="longueur jusqu'a end"
	add t0,t1,t2		# t0="décalage non corigé"
	addi t0,t0,1		# t0="décalage"
	beq t0,zero,recopy_middel
	addi t1,s11,16
	add a0,s6,t1			
	add a1,s6,t0
	add a1,a1,t1
	mul a3,s6,s10
	add a3,a3,s9		
	li a2,1
	li a6,0
	mv a4,t0
	beq zero,a3,zero_final_vers_gauche
	li a4,2				# s9="vide"
	bge a0,a1,copy
	li a2,-1
	add a1,a1,a3
	add a0,a0,a3
	addi a1,a1,-1
	addi a0,a0,-1
	mv a6,a3
	j copy

zero_final_vers_gauche:			# peut étre problématique éfface avec des \0 la ram de s9 a s5
	bge a4,zero,recopy_middel
	li a0,0
	addi t0,s11,16
	add a1,s5,t0
	addi a1,a1,2
	add a2,s9,t0
	call write
	j recopy_middel

write: # arg a0 a écrire a1 start inc a2 stop exc en b
	bge a1,a2,exit
	sb a0,0(a1)
	addi a1,a1,1
	j write
add_zero_end:
	add a6,a6,a1
	sb zero, 1(a6)      # ajoute le \0 final
	j recopy_middel
recopy_middel:	# arg: 
	li a4,3
	addi a1,s11,16
	add a1,s5,a1
	addi a1,a1,1
	addi a0,sp,1
	li a2,1
	mul t0,sp,s10
	add a3,t0,s8
	j copy

copy:			# arg: adresse copy dans a0 adresse de paste a1 direction dans a2 longueur de la copy dans a3
	beq	a3,zero,aiguillage
	add a3,s10,a3
	lb t0,0(a0)
	sb t0,0(a1)
	add a0,a0,a2
	add a1,a1,a2
	j copy

clear_register:			#prepare les variables puis relance
	li a0,0
	li a1,0
	li a2,0
	li a3,0
	li a7,0
	li t0,0
	li t1,0
	li t2,0
	li t3,0
	li t4,0
	li s0,0
	li s1,0
	li s2,0
	li s3,0
	li s4,0
	li s5,0
	li s6,0
	li s7,0
	fcvt.d.w fa1,zero
	fcvt.d.w ft1,zero
	fcvt.d.w fs0,zero
	fcvt.d.w fs1,zero
	fcvt.d.w fs2,zero
	fcvt.d.w fa0,zero
	ret


exit:				#sorte d'une boucle et va a l'adresse de retour
	ret

next_operation:
	call clear_register
	lw ra,8(s11)
	ret

restart:
	addi a0,s11,16       # adresse du début de la chaine
    call message
	call clear_register
	lw ra,12(s11)
	#ret

Cstop:				#arrete le programme
