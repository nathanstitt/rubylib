#!/usr/bin/ruby

require 'nas/payment/credit_card/batch'


NAS::Payment::CreditCard::Batch.incomplete do | batch |

    auth = batch.authorization

    res = NAS::Payment::CreditCard::Charge.from_authorization( auth, amount )

    if ! res['error'].empty?
	batch.status='Error: ' + res['error']
    else
	batch.status=res['approved'] + ' : ' + res['ordernum']
    end

    batch.complete=true
end
