require 'nas/inv/sales_order'
#require 'panda'
#require 'nas/pdf/ezwriter'
require 'nas/pdflib'

module NAS

module INV

class PackSlipPDF

    LINE_HEIGHT=15

    def initialize( so, filename, skus, hand_write, complete )
	@hand_write=hand_write
	@complete=complete
	@skus=skus
	@page_num = 0
	make_pdf(so,filename )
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

	if ! addr.unparsable.empty?
	    line3=addr.unparsable
	else
	    line3 = addr.city + ',' + addr.state + ' ' + addr.zip
	end
	if line3.size > 2
	    y-=LINE_HEIGHT
	    pdf.set_text_pos( x, y )
	    pdf.show( line3 )
	end
    end

    def show_sku_line( pdf, y,req,ship,backord,number,descrip )
	pdf.show_boxed(req.to_s,30,y,35,12,'center','')
	pdf.show_boxed(ship.to_s,75,y,35,12,'center','')
	pdf.show_boxed(backord.to_s,120,y,35,12,'center','')
	pdf.show_boxed(number,170,y,100,12,'left','')
	pdf.show_boxed(descrip,250,y,300,12,'left','')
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

   def make_pdf( so, filename )

       pdf = PDF.open( filename )

       @times_roman = pdf.findfont("Times-Roman", "host", false)
       @times_bold = pdf.findfont("Times-Bold", "host", false)
       @sku_font = pdf.findfont("Courier", "host", false)

       make_template( pdf,so )

       pdf.set_info(PDF::INFO_CREATOR, 'Alliance Medical')

       pos = make_page( pdf, so )

       show_sku_header( pdf,pos )
       pos-=3
       pdf.setfont( @sku_font,10 )

       for sku in @skus
	   pos-=LINE_HEIGHT
	   if @hand_write
	       show_sku_line(pdf,pos, sku.req, '_____', '_____', 
			     sku.code,sku.descrip )
	   else
	       show_sku_line(pdf,pos, sku.req,sku.qty_shipped, 
			     sku.back_ordered, sku.code,sku.descrip )
	   end
	   if pos < 85
	       pos = continued_new_page(pdf,so)
	       show_sku_header(pdf,pos )
	       pdf.setfont( @sku_font,10 )
	   end
       end
       if pos < 100
	   pos = continued_new_page(pdf,so)
       end
       

       pos-=25

#       show_totals( pdf, so, pos )

       make_horizontal_line( pdf,pos+15 )

       if so.picked?
	   pos-=25
	   pick_line=sprintf("Picked by: %s @ %s",so.picked_by, so.picked_on.strftime("%m-%d-%Y %I:%M%p") )
	   pdf.show_boxed(pick_line, 20, pos, 0,0,'left','')
       end

       if so.shipped?
	   pos-=25
	   pick_line=sprintf("Packed/Shipped by: %s @ %s",so.shipped_by, so.shipped_on.strftime("%m-%d-%Y %I:%M%p") )
	   pdf.show_boxed(pick_line, 20, pos, 0,0,'left','')
       end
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
       show_sku_line(pdf,pos,'Req','Ship','Back','Item #','Description')
       make_horizontal_line( pdf,pos-2 )
   end

   def make_page( pdf,so )
       @page_num += 1
       pdf.begin_page( PDF::LETTER_WIDTH, PDF::LETTER_HEIGHT )
       pdf.place_image( @template, 0, 0, 1 )
       pdf.setfont(@times_bold, 12)
       pdf.show('Page: ' + @page_num.to_s, 300, 40 )
       @template_end_pos
   end

   def make_template( pdf,so )
       pos = 740
       logo_image = pdf.open_image_file('png',"#{LocalConfig::NAS_LIB_ROOT}misc/logo.png")
#       tf = "/tmp/barcode#{$$}.png"
#       `barcode -g1140x800 -E -b #{so.pk.to_s} | convert  - #{tf}`
#       barcode_image = pdf.open_image_file('png',tf)
#       File.unlink( tf )
       @template = pdf.begin_template( PDF::LETTER_WIDTH, PDF::LETTER_HEIGHT )
       pdf.place_image(logo_image, 20, pos-50, 0.1)
#       pdf.place_image(barcode_image, 480, pos-60, 0.1)

       if @complete
	   pdf.setfont(@times_bold, 16)
	   pdf.show_boxed('COMPLETE order packing slip', 140, pos, 350,18,'center','')
	   pdf.setfont(@times_bold, 12)
	   pdf.show_boxed('( lists all the items shipped in this shipment )', 140, pos-20, 350,18,'center','')
       else
	   pdf.setfont(@times_bold, 16)
	   pdf.show_boxed('PACKAGE ONLY packing slip', 140, pos, 350,18,'center','')
	   pdf.setfont(@times_bold, 12)
	   pdf.show_boxed('( lists ONLY items in the attached mixed-contents package )', 140, pos-20, 350,18,'center','')
       end

       if so.partial
	   pdf.setfont(@times_bold, 16)
 	   pdf.show('THIS ORDER HAS PARTIAL SHIPMENT',160,pos-35 )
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
       pdf.show("SONO: #{so.number}", 20, pos).to_s
       pdf.show('Ordered: ' + so.taken_on.strftime("%m-%d-%Y"), 170, pos).to_s
       pdf.show('Ship: ' + so.ship_method.to_s, 330, pos).to_s
       pdf.show_boxed("Customer: #{so.custno}",400,pos,200,15,'right','')
       pos -= 15
       pdf.show('Terms: ' + so.payment_terms.to_s, 20, pos)
       pdf.show_boxed('PONO: ' + so.ponum.to_s, 300, pos, 300,15,'right','')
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
