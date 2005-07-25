#!/usr/bin/ruby

require 'nas/dbtables/dbtables'
require 'parsedate'
require 'date'
require 'nas/address.rb'
require 'nas/inv/so_sku'
require 'nas/address'
require 'nas/inv/sales_order'

#Item = Struct.new("Item", :bin, :req, :num, :description, :unit_price, :ext_price )
#Address = Struct.new("Address", :name, :line1, :line2, :city, :state, :zip )
#SaleOrder = Struct.new( "SaleOrder", :items, :number, :custno, :bill_addr, :ship_addr, :date, :ship_method, :payment, :ponum, :salesmn, :non_tax_subtotal, :taxable_subtotal, :tax_percentage, :tax_amount, :total, :comments )

module NAS

module INV 

class SO
    attr_accessor :number, :custno
end

class ParseSO

    def initialize( file_name, printed_by )
	@lines = Array.new
	File.open( file_name, 'r' ){ |file|  
	    file.each_line{ | line | @lines.push( line.chomp ) }
	}
	parse_file(printed_by)
    end

    
    def parse_file(printed_by)
	@sos = Array.new
	cur_pos = 0
	while cur_pos < @lines.size-1
	    results = parse_so( cur_pos )
	    if results.is_a? Array
		cur_pos = results.first
		so = results[1]
		so.printed_by = printed_by
		@sos.push( so )
	    else
		cur_pos=results
	    end
	end
	@sos
    end

    def get_comments( pos, so )
	comments=Array.new
	pos.times do
	    if @lines[ pos ].size > 1
		while @lines[ pos ].size > 1
		    comments.push(@lines[ pos ].strip)
		    pos-=1
		end
		break
	    end
	    pos-=1
	end
	comment=String.new
	comments.reverse_each{ | line | comment+=line+"\n" }
	so.comments=comment
    end

    def get_totals( pos, so )
	for i in pos..@lines.size-1
	    if @lines[ i ].slice(58..76) == 'NonTaxable Subtotal'
		pos = i
		break
	    end
	end
	so.non_tax_subtotal = @lines[ pos   ].slice(77..96).strip
	so.taxable_subtotal = @lines[ pos+1 ].slice(77..96).strip
	so.tax_percentage   = @lines[ pos+2 ].slice(64..68).strip
	so.tax_amount       = @lines[ pos+2 ].slice(77..96).strip
	so.total            = @lines[ pos+3 ].slice(77..96).strip
	return pos
    end

    def skip_sono(pos)
	pos+=26
	continue=true
	while continue
	    continue = false
	    while @lines[ pos ].size < 135
		pos+=2
	    end
	    if @lines[ pos+3 ].slice( 60..68 ) == "Continued"
		pos+=31
		continue = true
	    end
	end
	for i in pos..@lines.size-1
	    if @lines[ i ].slice(58..76) == 'NonTaxable Subtotal'
		pos = i
		break
	    end
	end
	pos+=3
	return pos
    end

    def parse_so( pos )
	line = @lines[ pos+1 ]
	sono = line[ 81..line.size ].strip
	if sono =~ /^B/
	    return skip_sono(pos)
	end
	line = @lines[ pos+3 ]
	socn = line[ 81..line.size ].strip
	so = NAS::INV::SalesOrder.get( sono,socn )
	so.picked=nil
	so.canceled=false
	so.partial = ( ( @lines[pos+8] =~ /PARTIAL/ ) != nil )
	get_addresses( so, pos+11 )
	get_so_details( so, pos+21 )
	pos+=26
	continue = true
	skus=Array.new
	while continue
	    continue = false
	    while sku = get_sku( pos )
		pos+=2
		skus.push( sku )
	    end
	    if @lines[ pos+3 ].slice( 60..68 ) == "Continued"
		pos+=31
		continue = true
	    end
	end
	so.set_skus( skus )
	pos=get_totals( pos, so )-1
	get_comments( pos, so ) 
	pos+=4
	return [ pos, so ]
    end

    def get_sku(  pos )
	line = @lines[ pos ]
	return nil if line.size < 135
	skuh = Hash.new
	skuh['bin'] = line[0..6].strip
	skuh['code'] = line[24..38].strip
	skuh['descrip']= line[77..111].strip
	skuh['unit_price'] = line[112..120].strip
	skuh['ext_price'] = line[121..line.size].strip
	sku=nil
	sku = NAS::INV::SOSKU.find_one_matching( skuh )
	sku = NAS::INV::SOSKU.new( skuh ) if ! sku
	sku.req = line[7..11].strip.to_i
	return sku
    end

    def get_so_details( so, pos )
	line = @lines[ pos ]
	so.ship_method = line[15..38].strip
	so.payment_terms = line[62..line.size].strip
	line = @lines[ pos+2 ]
	so.ponum = line[3..22].strip
	d=ParseDate::parsedate( line[26..33].strip,true )
	so.taken_on = Date.new( d[0], d[1], d[2] )
	so.sales_territory = line[50..60].strip
    end

    def get_addresses( so,pos )
	bill=Array.new
	ship=Array.new
	for pos in pos..pos+4
	    line = @lines[pos]
	    b = line[0..57]
	    s = line[57..line.size].strip
	    bill.push( b ) if ! b.empty?
	    ship.push( s ) if ! s.empty?
	end
	so.bill_addr=make_address( bill )
	so.ship_addr=make_address( ship )
    end

    def make_address( lines )
	addr = Hash.new
	while lines.size > 4 || lines[ lines.size-1 ].length < 6
	    lines.pop
	end
	last = lines.pop
	pr = NAS::Address.ParseLastLine( last )
	if pr.success?
	    unparsed = ''
	else
	    unparsed = last
	end

	if lines.size == 3
	    line2 = lines[2].strip
	    line1 = lines[1].strip
	    name  = lines[0].strip
	elsif lines.size == 2
	    line2 = ''
	    line1 = lines[1].strip
	    name  = lines[0].strip
	elsif lines.size == 1
	    line2 = line1 = ''
	    name  = lines[0].strip
	elsif lines.size == 0
	    name = last.strip
	    line2 = line1 = name = ''
	end
	return NAS::Address.Find_or_Create( name, '', line1, line2, pr.city, pr.state, pr.zip, '', unparsed )
    end



    def orders
	@sos
    end


end

end

end
