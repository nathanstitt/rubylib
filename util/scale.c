/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <errno.h>
#include <unistd.h>
#include <termios.h>


int main( int argc, char **argv ){
	char buf[1000];
	int port, num;
	struct termios options;

	if ( argc < 2 ){
		printf("usage: scale <serial_port>\n");
		exit(1);
	}

	port = open( argv[1] , O_RDWR | O_NDELAY );

	bzero(&options, sizeof(options)); /* clear struct for new port settings */
 	options.c_iflag=1;
  	options.c_cflag = -2147479571;

   	tcsetattr( port,TCSANOW,&options);

  	num=write( port,"\r",1);
	if ( num == -1) {
		printf("ERROR -> FAILED TO OPEN SERIAL PORT <- ERROR!\n");
		close(port);
		exit(1);
	}
	usleep(80000);
  	num = read(port, buf, 1000);

	if ( num < 2 ){
		printf("ERROR -> FAILED TO READ WEIGHT FROM SERIAL PORT <- ERROR!\n");
		close(port);
		exit(1);
	}

	buf[num-2]='\0';
  	printf("%s\n", buf);

	close(port);
	exit(0);
}
