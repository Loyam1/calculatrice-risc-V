.data
bienvenue: .asciz "\nbienvenue dans le programme nombresatrice en risc-v créer par Loyam (V2)\ntu peux entrer des nombress décimaux de type x(+-*/^)y avec x et y positif"
quel: .asciz "\n\tquel est ton nombres ?\t"
syntaxe: .asciz "erreur de syntaxe taper /help pour les commendes"
help: .asciz "/help"
MChelp: .asciz "/help : affiche cette aide\n/stop : arrette le programe\ntu peux entrer des nombress décimaux de type x(+-*/^)y avec x et y positif"
stop: .asciz "/stop"
#e==>/help	t==>/stop	i==>/historique		

.global main
.text

main:
	addi sp,sp,-28		# réserve de la mémoir
	fcvt.d.w fs11,zero	# fs11="0"
	la a0,bienvenue		# a0="text de bienvenue"
	call message		# appelle la fonction message
	mv a2,sp			# a2="début ram"
	li t0,0
	fcvt.d.w fs0,t0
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
	addi a2,sp,4		#décalle l'adresse retour de 4 et l'enregistre dans a2
	call save_adresse	#appelle save_adresse
	li s2,0				# s2="priorité max"
    li a3,0             # a3="un conteur pour signe"
	li a4,1				# a4="valeur aiguillage vers max_priorité"
	li a5,1				# a5="valeur ajouter pour signe"
    call signe			# arg: a5,a4,a3,s0
# signe mette s2="priorité max"	s4="valeur ascii signe du signe qu'il faut calculer"	s3="position dans s0 du signe qu'il faut calculer"
    mv s1,a3            # s1="nb de caractère"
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
    call converti       # arg: a1=start==>a2=stop s3,s5 résulta dans a0 a3="nb chifre après la virgule"
	fcvt.d.w fs1,a0     # fs1="nb 1"
	li t0,-1
	mul a3,a3,t0
	mv a1,a3
	li t0,10
	fcvt.d.w fa0,a0
	call exposant_prépa
	fmul.d fs1,fa1,fs1	# fs1="nb 1 décimal"
	mv a1,s3
	mv a2,s6
	li a0,0
	li a3,0
    call converti     	# arg: a1=start==>a2=stop s4,s6 résulta dans a0 a3="nb chifre après la virgule"
	fcvt.d.w fs2,a0     # fa0="nb 2"
	li t0,-1
	mul a1,a3,t0
	li t0,10
	fcvt.d.w fa0,a0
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
#	li t0,47
#	beq t0,s4,di
#	li t0,94
#	beq t0,s4,expo

addition:			# additionne
	fadd.d fs3,fs1,fs2
	j Cstop

soustraction:			#soustrais
	li t0,-1
	fcvt.d.w ft0,t0
	fmul.d fs2,fs2,ft0
	fadd.d fs3,fs1,fs2
	j Cstop

multiplication:			#multiplie
	fmul.d fs3,fs1,fs2
	j Cstop

#division:			#divise si l'utilisateur le demende
#	mv s2,a3		#cf addition
#	call s_c		#cf addition
#	fdiv.d fs2,fs0,fs1	#divise
#	call résultat		#affiche le résultat
#	j restart		#cf addition
#
#exposant:
#	mv s2,a3
#	call s_c
#	fadd.d fa0,fs0,fs11
#	fcvt.w.d a1,fs1
#	call exposant_prépa
#	fadd.d fs2,fa1,fs11
#	j restart
#	call résultat

exposant_prépa:			#met fa1 a fa0 a la puissance de a1
	li t0,1
	fcvt.d.w fa1,t0
	beq a1,zero,exit
	fadd.d fa1,fa0,fs11
	blt a1,zero,exposant_neg
	li t1,-1
	j exposant_calcul

exposant_neg:
	li t1,-1
	mul a1,a1,t1
	li t1,1
	mv t3,ra
	call exposant_calcul
	mv ra,t3
	li t1,1
	fcvt.d.w ft1,t1
	fdiv.d fa1,ft1,fa1
	ret 
exposant_calcul:		# agr: a1: nb +/- du nombre de l'exposant et t1 l'inverse du signe de a1 résultat dans fa1
	add a1,a1,t1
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
	li t1,10			# t1="10"
	mul a0,a0,t1		# décale le nombre
	addi t0,t0,-48		# t0="str du chifre"
	add a0,a0,t0		# additionne se chifre et le nombre
	j converti			#recomence la boucle
	
point:					# point
	li t0,-1
	mul t0,a1,t0
	add t0,a2,t0
	addi a3,t0,-1		# a3="nb chifre après la virgule"
	j converti

signe:
	add t1,s0,a3
	lb a2,0(t1)				# a2="caractère de s0"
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
message:			# ecrit dans la console le text dans a2
	li a7,4
	ecall
	ret

ecoute:				# écoute le nombres de l'utilisateur avec 32 octet max et le sauvegarde dans a0
	addi a0, sp, 12	# laise 12o dans sp
	li a7,8			# a7="8"
	li a1,32		# a1="32 (octet max)"
	ecall			# a0="nombres de l'utilisateur"
	ret

save_adresse:		# sauvegarde l'adresse retour dans l'emplacement mémoir contenue dans a2
	sw ra,0(a2)
	ret

exit:				#sorte d'une boucle et va a l'adresse de retour
	ret

restart:			#prepare les variables puis relance
	lw ra,0(sp)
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

aiguillage:		# en fonction de la valleur dans a4 ne j au même label
	li t0,0		# t0="exit"
	beq t0,a4,exit
	li t0,1		# t0="max priorité"
	beq t0,a4,max_priorité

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
	j restart

Chelp:				#affiche le texte de help
	la a0,MChelp
	call message
	j restart

Cstop:				#arrete le programme
mv a0,s0   # Récupère le caractère
li a7,4
ecall
fadd.d fa0,fs0,fs3   # Récupère le caractère
li a7,3
ecall