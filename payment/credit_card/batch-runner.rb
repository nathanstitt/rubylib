#!/usr/bin/ruby

require 'nas/payment/credit_card/batch'

batches = Array.new
NAS::Payment::CreditCard::Batch.incomplete{ | b | batches.push(  b ) }

batches.each{ | batch |
    begin
	res = NAS::Payment::CreditCard::Charge.from_batch( batch )

	if ! res['error'].empty?
	    batch.status='Error: ' + res['error']
	else
	    batch.status=res['approved'] + ' : ' + res['ordernum']
	  
	end
    rescue  Exception
	msg = ''
	for line in $!.backtrace
	    msg += line
	end
	batch.status='EXCEPTION: ' + $!.to_s + ' : ' + msg
    end
}

sleep( 20 )

batches.each{ | batch | batch.complete=true }
