
require 'socket'
require 'nas/customer'
module NAS

module INV


module WorldShip

    def WorldShip.GetSocket
	TCPSocket.new( LocalConfig::UPS_WORLDSHIP_IP, LocalConfig::UPS_WORLDSHIP_PORT )
#	return $stderr
    end

    def WorldShip.CloseSocket(sock)
	sock.shutdown
    end

    def WorldShip.set_address( so )
    	begin
	     customer = Customer.find( so.custno )
	rescue

	end
	sock=WorldShip.GetSocket
	sock.puts( "NEWSHIPMENT" )
	sock.puts( so.ship_addr.name )
	sock.puts( so.ship_addr.line1 )
	sock.puts( so.ship_addr.line2 )
	sock.puts( so.ship_addr.city )
	sock.puts( so.ship_addr.state )
	sock.puts( so.ship_addr.zip )
	if customer
	   sock.puts( customer.phone )
	else
	    sock.puts
	end
	sock.puts
	sock.puts( pk.to_s + ':1' )
	sock.puts
	WorldShip.CloseSocket(sock)
    end

    def WorldShip.add_package( so, total_num, weight )
	num = so.pk.to_s + ':' + so.num_packages.to_s
	sock=WorldShip.GetSocket
	sock.puts "ADDPACKAGE" 
	sock.puts num
	sock.puts weight
	if total_num > 0
	    sock.puts total_num.to_s
	else
	    sock.puts
	end
	WorldShip.CloseSocket(sock)
    end


    def WorldShip.complete_shipment( so, weight )
	sock=WorldShip.GetSocket
	sock.puts( "COMPLETESHIPMENT" )
	sock.puts so.pk.to_s + ':' + so.num_packages.to_s
	sock.puts weight.to_s
	WorldShip.CloseSocket(sock)

    end

end

end

end
