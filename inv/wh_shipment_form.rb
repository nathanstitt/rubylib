require 'nas/inv/sales_order'
require 'nas/pdf'
require 'tempfile'

module NAS

module INV

class WHShipmentForm < NAS::PDF

    LINE_HEIGHT=15
    attr_reader  :addr_start_y_position, :addr_end_y_position

    def initialize( so )
	super()
	self.AliasNbPages
	@so=so
	@page_num = 0

	self.AddPage
	count=0
	each_sku do | sku |
	    add_sku(sku)
	    if (count+=1) > 30
		count=0
		add_continued_on_new_page
		self.AddPage    
	    end
	end
	
	if self.GetY > ( 250 - self.ending_space_needed ) # have we room for subtotals?
	    add_continued_on_new_page
	    @suppress_headings=true
	    self.AddPage
	end
	finalize
    end

    def each_sku
	@so.skus.each{ | s | yield s }
    end

    def finalize
	top=self.GetY
	add_totals(140)
	bot=self.GetY
	self.SetY(top)
	add_history
	self.Ln
	add_comments
    end

    def display
	file=Tempfile.new('ship-form-display-')
	self.Output( file )
	file.flush
	`xpdf #{file.path}`
	file.unlink
    end

    def print_command
	LocalConfig::DEFAULT_PRINTER_COMMAND
    end

    def print
	file=Tempfile.new('ship-form-print-')
	self.Output( file )
	file.flush
	`#{print_command} #{file.path}`
	file.unlink
    end


   # NOOPs in base class
   def add_history
   end
   def add_sku_header
       self.SetY( self.addr_end_y_position )
   end
   def add_sku( sku )
   end
   def add_totals(x)
   end
   def add_comments
   end

   def ending_space_needed
       0
   end

   def add_continued_on_new_page
       self.SetLargeFont
       SetXY( 0, 255 )
       Cell(0,5,"( Continued on page #{self.PageNo+1} )", 0, 0,'C' )
       self.SetStdFont
   end


   def add_logo
   end

   def add_barcode( so )
   end

   def add_partial_warning( so )
   end

   def left_margin
       10
   end

   def right_margin
       210
   end
   def top_margin
       15
   end
   def add_so_details( so )
       SetXY( 10, self.top_margin )
       self.SetLargeFont
       Cell( 65,6,"PONO: #{so.ponum}",1,0,'L' )
       Cell( 40,6,"Ordered: #{so.taken_on.strftime('%m-%d-%Y')}",1,0,'C' )
       Cell( 30,6,"Ship: #{so.ship_method}",1,0,'C' )
       Cell( 65,6,"Customer: #{so.custno}",1, 1,'R' )
       Cell( 45,6,"Ordered: #{so.taken_on.strftime('%m-%d-%Y')}", 1,0,'L' )
       Cell( 60,6,"Terms: #{so.payment_terms}", 1,0,'C' )
       Cell( 45,6,"Shipment: #{so.db_pk}",1,0,'C' )
       Cell( 50,6,"SONO: #{so.number}", 1,1,'R' )
   end

   def add_address( addr )
       Cell( 100, 4, addr.name, 0, 2 )
       Cell( 100, 4, addr.line1, 0, 2 ) if ! addr.line1.empty?
       Cell( 100, 4, addr.line2, 0, 2 ) if ! addr.line2.empty?
       Cell( 100, 4, addr.cityStateZip, 0, 1 )
   end


   def add_billing_address( addr )
       @addr_start_y_position=self.GetY
       SetX( 20 )
       self.SetLargeFont
       Cell( 100, 6, 'Billing', 0, 2 )
       self.SetStdFont
       add_address( addr )
       @addr_end_y_position=self.GetY-5

   end

   def add_shipping_address( addr )
       SetXY( 130,addr_start_y_position )
       self.SetLargeFont
       Cell( 100, 6, 'Shipping', 0, 2 )
       self.SetStdFont
       add_address( addr )
       @addr_end_y_position=self.GetY-5 if self.GetY-5 > @addr_end_y_position
   end

   def add_footer
       self.SetXLargeFont
       SetXY( 10, 268 )
       Cell( 0, 6, "Page #{self.PageNo}/{nb}", 'T', 0,'C' )
       self.SetStdFont
   end

   def AcceptPageBreak
       false
   end

   def AddPage(orient='')
       super(orient)
       add_footer
       add_logo
       add_partial_warning( @so )
       add_so_details( @so )
       add_billing_address( @so.bill_addr )
       add_shipping_address( @so.ship_addr )
       add_barcode( @so )
       add_sku_header
   end
end


end # module inv

end # module NAS
