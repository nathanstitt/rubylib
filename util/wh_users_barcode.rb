require 'nas/inv/sales_order'
#require 'panda'
#require 'nas/pdf/ezwriter'
require 'nas/pdflib'
require 'ldap'

module NAS

module Util

class WhUsersBarcode

    LINE_HEIGHT=15

    def initialize( filename )
	make_pdf( filename )
	@filename = filename
    end

    def print
	`#{LocalConfig::PACKSLIP_PRINTER_COMMAND} #{@filename}`
    end

    def display
	`xpdf #{@filename}`
    end

    def show_address( pdf,x,y,addr )
	pdf.set_text_pos( x, y )
	pdf.show( addr.name )
	if ! addr.line1.empty?
	    y-=LINE_HEIGHT
	    pdf.set_text_pos( x, y )
	    pdf.show( addr.line1 )
	end
	if ! addr.line2.empty?
	    y-=LINE_HEIGHT
	    pdf.set_text_pos( x, y )
	    pdf.show( addr.line2 )
	end
	line3 = addr.city + ',' + addr.state + ' ' + addr.zip
	if ! line3.empty?
	    y-=LINE_HEIGHT
	    pdf.set_text_pos( x, y )
	    pdf.show( line3 )
	end
    end

    def show_sku_line( pdf, y,req,backord,ship,number,descrip )
	pdf.show(req,30,y)
	pdf.show(ship,55,y)
	pdf.show(backord,110,y)
	pdf.show(number,170,y)
	pdf.show(descrip,250,y)
    end

    def make_horizontal_line( pdf,pos )
	make_line( pdf,[20,pos],[600,pos] )
    end

    def make_line( pdf,b, e )
       pdf.setlinewidth(1)
       pdf.moveto( b[0],b[1] )
       pdf.lineto( e[0],e[1] )
       pdf.stroke
    end

   def make_pdf( filename )

       pdf = PDF.open( filename )

       @times_bold = pdf.findfont("Times-Bold", "host", false)


       pdf.set_info(PDF::INFO_CREATOR, 'Alliance Medical')

       pos = 700

       pdf.begin_page( PDF::LETTER_WIDTH, PDF::LETTER_HEIGHT )
       pdf.setfont(@times_bold, 36)

	ldap=LDAP::Conn.new(host = "mushroom", port = LDAP::LDAP_PORT)
	ldap.set_option(LDAP::LDAP_OPT_PROTOCOL_VERSION,3)
	ldap.bind("cn=admin,dc=allmed,dc=net", 're90x' )
	res = ldap.search( "ou=Groups,dc=allmed,dc=net", LDAP::LDAP_SCOPE_SUBTREE,"(cn=WhUsers)" ){ | entry |
	    entry.vals("memberUid").sort.each{ |uid| 
	       tf = "/tmp/barcode#{$$}.png"
	       `barcode -n -g1000x200 -E -b 'SETUSER#{uid}' | convert  - #{tf}`
	       barcode_image = pdf.open_image_file('png',tf)
	       pdf.place_image(barcode_image, 200, pos, 0.35)
	       pdf.show_boxed(uid,180,pos+35,0,0,'right','')
	       File.unlink( tf )
	       pos-=120
	    }
	}
	ldap.unbind





  

       pdf.end_page
       
       
       pdf.close
   end

   def continued_new_page(pdf,so)
       pdf.setfont( @times_bold,12 )
       pdf.show('( Continued on page ' + (@page_num+1).to_s + ' )', 260, 60 )
       pdf.end_page
       make_page( pdf, so )
   end

   def show_totals( pdf, so, pos )
       pdf.setfont(@times_bold, 12)
       make_horizontal_line( pdf,pos+15 )
       pdf.show_boxed('NonTaxable Subtotal',525,pos,0,0,'right','')
       pdf.show_boxed(so.non_tax_subtotal,590,pos,0,0,'right','')
       pos-=LINE_HEIGHT
       pdf.show_boxed('Taxable Subtotal',525,pos,0,0,'right','')
       pdf.show_boxed(so.taxable_subtotal,590,pos,0,0,'right','')
       pos-=LINE_HEIGHT
       pdf.show_boxed('Tax',525,pos,0,0,'right','')
       pdf.show_boxed(so.tax_amount,590,pos,0,0,'right','')
       pos-=LINE_HEIGHT
       pdf.show_boxed('Total Order',525,pos,0,0,'right','')
       pdf.show_boxed(so.total,590,pos,0,0,'right','')
   end

   def show_sku_header(pdf,pos)
       show_sku_line(pdf,pos,'Req','Back','Ship','Item #','Description')
       make_horizontal_line( pdf,pos-5 )
   end

   def make_page( pdf,so )
       @page_num += 1

       pdf.show('Page: ' + @page_num.to_s, 300, 40 )
       @template_end_pos
   end

   def make_template( pdf,so )
       pos = 740
       logo_image = pdf.open_image_file('png',"#{LocalConfig::NAS_LIB_ROOT}misc/logo.png")


       if so.partial
	   pdf.setfont(@times_bold, 16)
 	   pdf.show('THIS ORDER HAS PARTIAL SHIPMENT',140,pos-20 )
       end
#        if so.reprint?
# 	   pdf.setfont(@times_bold, 20)
# 	   pdf.show('REPRINT!', 250, pos )
# 	   pdf.setfont(@times_bold, 12)
# 	   pos-=15
# 	   pdf.show_boxed('Print',130,pos,100,12,'center','')
# 	   pdf.show_boxed('Pick', 240,pos,100,12,'center','')
# 	   pdf.show_boxed('Ship', 350,pos,100,12,'center','')
# 	   for oso in so.other_copies
# 	       pos -= 15
# 	       pdf.show( oso.printed_by.to_s + ' ' + oso.printed_on.strftime("%I:%M %m-%d-%y"), 130,pos )
# 	       if oso.picked?
# 		   pdf.show( oso.picked_by + '@' + oso.picked_on.strftime("%I:%M %m-%d-%y"), 240, pos )
# 	       end
# 	       if oso.shipped?
# 		   pdf.show( oso.shipped_by + '@' + oso.shipped_on.strftime("%I:%M %m-%d-%y"), 350, pos )
# 	       end
# 	   end
#        end
       pos = 670 if pos > 670
       pdf.setfont(@times_bold, 14)
       make_horizontal_line( pdf,pos )
       pos -= 15
       pdf.show("#{so.custno} #{so.number}", 20, pos).to_s
       pdf.show('Ship: ' + so.ship_method.to_s, 150, pos)
       pdf.show('Terms: ' + so.payment_terms.to_s, 250, pos)
       pdf.show('Ordered: ' + so.taken_on.strftime("%m/%d/%Y"), 470, pos)
       pos -= 10
       make_horizontal_line( pdf,pos )
       pos -= 20
       pdf.show( 'Billing',50,pos )
       pdf.show( 'Shipping',400,pos )

       pdf.setfont(@times_roman, 12)
       pos -= 18
       show_address( pdf,50,pos,so.bill_addr )
       show_address( pdf,400,pos,so.ship_addr )

       make_horizontal_line( pdf, 50 )

       pdf.end_template
       @template_end_pos = pos-70
   end
end


end # module inv

end # module NAS
