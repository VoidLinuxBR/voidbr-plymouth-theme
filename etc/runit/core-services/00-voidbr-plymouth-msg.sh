#!/bin/sh
# /etc/runit/core-services/00-voidbr-plymouth-msg.sh
#
# Os core-services são carregados com '.' no mesmo shell do /etc/runit/1,
# então redefinir msg() aqui vale para todos os scripts seguintes do stage 1.
# Cada mensagem continua indo pro console e também vai pra linha de status do splash.

command -v plymouth >/dev/null 2>&1 || return 0
plymouth --ping 2>/dev/null || return 0

# Idioma do sistema (/etc/locale.conf), lido uma vez: no stage 1 do runit
# o LANG ainda não está no ambiente. Só vale dentro de _voidbr_plymouth_text,
# que roda num subshell (o $(...) do msg()), então não muda o idioma dos
# outros scripts do boot.
_voidbr_plymouth_lang=$( . /etc/locale.conf 2>/dev/null; printf '%s' "${LANG:-}")
_voidbr_plymouth_language=$( . /etc/locale.conf 2>/dev/null; printf '%s' "${LANGUAGE:-}")

_voidbr_plymouth_text() {
	export TEXTDOMAINDIR=/usr/share/locale TEXTDOMAIN=00-voidbr-plymouth-msg
	[ -n "$_voidbr_plymouth_lang" ] && export LANG="$_voidbr_plymouth_lang"
	[ -n "$_voidbr_plymouth_language" ] && export LANGUAGE="$_voidbr_plymouth_language"
	unset LC_ALL LC_MESSAGES
	# A fonte que o plymouth leva no initramfs pode não ter as letras de
	# japonês, coreano e chinês: nesses idiomas o splash fica em inglês.
	case "${LANGUAGE:-$LANG}" in
	ja* | ko* | zh*) export LANGUAGE=en ;;
	esac
	command -v gettext >/dev/null 2>&1 || gettext() { printf '%s' "$1"; }

	case "$1" in
	"Mounting pseudo-filesystems"*) gettext 'Montando pseudo-sistemas de arquivos...' ;;
	"Loading kernel modules"*) gettext 'Carregando módulos do kernel...' ;;
	"Starting udev"*) gettext 'Detectando dispositivos...' ;;
	"Setting up TTYs font"*) gettext 'Configurando fonte do console...' ;;
	"Setting up keymap"*) gettext 'Configurando teclado...' ;;
	"Setting up RTC"*) gettext 'Ajustando relógio...' ;;
	"Activating encrypted devices"*) gettext 'Ativando discos criptografados...' ;;
	"Activating LVM"*) gettext 'Ativando volumes LVM...' ;;
	"Activating btrfs"*) gettext 'Ativando dispositivos btrfs...' ;;
	"Activating software RAID"*|"Activating dmraid"*) gettext 'Ativando RAID...' ;;
	"Checking filesystems"*) gettext 'Verificando sistemas de arquivos...' ;;
	"Mounting rootfs read-write"*) gettext 'Montando a raiz para leitura e escrita...' ;;
	"Mounting all non-network"*) gettext 'Montando sistemas de arquivos...' ;;
	*ZFS*) gettext 'Preparando ZFS...' ;;
	"Initializing swap"*) gettext 'Ativando swap...' ;;
	"Seeding random"*) gettext 'Inicializando gerador aleatório...' ;;
	"Setting up loopback"*) gettext 'Configurando rede local...' ;;
	"Setting up hostname"*) gettext 'Definindo nome da máquina...' ;;
	"Setting up timezone"*) gettext 'Definindo fuso horário...' ;;
	"Loading sysctl"*) gettext 'Aplicando configurações do kernel...' ;;
	*) printf '%s' "$1" ;;
	esac
}

# mesmo formato do msg() original do /etc/runit/functions
msg() {
	printf "\033[1m=> $@\033[m\n"
	plymouth display-message --text="$(_voidbr_plymouth_text "$*")" 2>/dev/null
}
