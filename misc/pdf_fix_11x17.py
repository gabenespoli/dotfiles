import pypdf


def split_11x17_pdf(filename):
    output_filename = filename + "_split.pdf"
    reader = pypdf.PdfReader(filename)
    writer = pypdf.PdfWriter()

    for page in reader.pages:
        # Get dimensions of the original 11x17 page
        width = float(page.mediabox.width)
        height = float(page.mediabox.height)

        # Determine orientation: landscape (17" wide x 11" tall) vs portrait (11" wide x 17" tall)
        if width > height:
            # Landscape 11x17 -> Split vertically down the middle into two Portrait 8.5x11 pages
            mid = width / 2

            # Left Half (Page 1)
            page_left = pypdf.PdfReader(filename).pages[reader.pages.index(page)]
            page_left.mediabox.upper_right = (mid, height)
            writer.add_page(page_left)

            # Right Half (Page 2)
            page_right = pypdf.PdfReader(filename).pages[reader.pages.index(page)]
            page_right.mediabox.lower_left = (mid, 0)
            writer.add_page(page_right)

        else:
            # Portrait 11x17 -> Split horizontally across the middle into two Landscape 8.5x11 pages
            mid = height / 2

            # Top Half (Page 1)
            page_top = pypdf.PdfReader(filename).pages[reader.pages.index(page)]
            page_top.mediabox.lower_left = (0, mid)
            writer.add_page(page_top)

            # Bottom Half (Page 2)
            page_bottom = pypdf.PdfReader(filename).pages[reader.pages.index(page)]
            page_bottom.mediabox.upper_right = (width, mid)
            writer.add_page(page_bottom)

    with open(output_filename, "wb") as f:
        writer.write(f)
    print(f"Successfully created '{output_filename}' with 2 pages!")
