
require 'socket'
require 'nas/customer'
module NAS

module INV


module WorldShip

    def WorldShip.set_address( so )
    	begin
	     customer = Customer.find( so.custno )
	rescue

	end
	sock=TCPSocket.new( LocalConfig::UPS_WORLDSHIP_IP, LocalConfig::UPS_WORLDSHIP_PORT )
	sock.puts( "NEWSHIPMENT" )
	sock.puts( so.ship_addr.name )
	sock.puts( so.ship_addr.line1 )
	sock.puts( so.ship_addr.line2 )
	sock.puts( so.ship_addr.city )
	sock.puts( so.ship_addr.state )
puts '|'+so.ship_addr.state+'|'
puts '|'+so.ship_addr.zip+'|'
	sock.puts( so.ship_addr.zip )
	if customer
	   sock.puts( customer.phone )
	else
	    sock.puts ''
	end
	sock.puts( '' )
	sock.puts( so.number ) #pk.to_s + ':1' )
	sock.puts( '' )
	sock.shutdown
    end

    def WorldShip.add_package( so, weight, skus )
	num = so.pk.to_s + ':' + so.add_package( skus ).to_s
	sock=TCPSocket.new( LocalConfig::UPS_WORLDSHIP_IP, LocalConfig::UPS_WORLDSHIP_PORT )
	sock.puts( "SETREFNUMBER1" )
	sock.puts( num )
	sock.shutdown
    end


    def WorldShip.complete_shipment( so, weight, skus )

	sock=TCPSocket.new( LocalConfig::UPS_WORLDSHIP_IP, LocalConfig::UPS_WORLDSHIP_PORT )
	sock.puts( "COMPLETESHIPMENT" )
	sock.puts( weight.to_s )
	sock.shutdown

	res = DB.instance.exec( "select tracking,print_id from ups_temp_tracking where print_id like '#{so.pk.to_s}:%'" )
	res.each do | tuple |
	    id = tuple[2].gsub(/\:.*/,'')
	    package_num = tuple[2].gsub(/.*\:/,'').to_i
	    sot = DBTables::SoTracking.new( Hash['sales_order_id'=>id,'weight'=>tuple[1],'tracking_number'=>tuple[0] ] )

	    for sku in so.get_package_skus( package_num )
		DBTables::TrackingSkuXref.new( Hash['tracking_id'=>sot.pk, 'sales_sku_id'=>sku.pk ] )
	    end
	end
    end

end

end

end
