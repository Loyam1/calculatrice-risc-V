.data
bienvenue: .asciz "\nbienvenue dans le programme calculatrice en risc-v créer par Loyam (V2)\ntu peux entrer des calculs décimaux de type x(+-*/^)y avec x et y positif"
quel: .asciz "\n\tquel est ton calcul ?\t"
syntaxe: .asciz "erreur de syntaxe taper /help pour les commendes"
help: .asciz "/help"
MChelp: .asciz "/help : affiche cette aide\n/stop : arrette le programe\ntu peux entrer des calculs décimaux de type x(+-*/^)y avec x et y positif"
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
	call save_adresse	# appelle save adresse 
	li s5,0				# s5="0"
	la a0,quel			# a0="text de quel"
	call message		# appelle la fonctin message
	call ecoute			# appelle la fonction ecoute
	mv s0,a0			# mets dans s0="calcul de l'utilisateur" le calcul de l'utilisateur au format ascci
	li t2,47			# t2="47"
	lb a2,0(s0)			# a2="premier caracter du calcul"
	beq a2,t2,commende	# si se caractère et un "/" c'est une commende a2="vide" t2="vide"
    j calcul

calcul:
	addi a2,sp,4		#décalle l'adresse retour de 4 et l'enregistre dans a2
	call save_adresse	#appelle save_adresse
    li a3,0             # a3="un conteur pour signe"
    call signe
    
    li s5,0             # pour fin de calcul

signe:
	add t1,s0,a3
	lb a2,0(t1)
	beqz a2,exit
	li t3,1
	li t2,43
	beq a2,t2,max_priorité
	li t2,45
	beq a2,t2,max_priorité
	li t3,2
	li t2,42
	beq a2,t2,max_priorité
	li t2,47
	beq a2,t2,max_priorité
	li t3,3
	li t2,94
	beq a2,t2,max_priorité
	li t3,4
	li t2,41
	beq a2,t2,max_priorité
	addi a3,a3,1
	j signe

max_priorité:
    addi a3,a3,1
	bge s5, t3,signe 
	mv s5,t3
	j signe

message:			# ecrit dans la console le text dans a2
	li a7,4
	ecall
	ret

ecoute:				# écoute le calcul de l'utilisateur avec 32 octet max et le sauvegarde dans a0
	addi a0, sp, 12	# laise 12o dans sp
	li a7,8			# a7="8"
	li a1,32		# a1="32 (octet max)"
	ecall			# a0="calcul de l'utilisateur"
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
	fcvt.d.w ft0,zero
	fcvt.d.w ft1,zero
	fcvt.d.w fs0,zero
	fcvt.d.w fs1,zero
	fcvt.d.w fs2,zero
	fcvt.d.w fa0,zero
	ret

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