@push('css')
    <link rel="stylesheet" href="use-bootstrap-tag.min.css" />
    <style>
        .chip-container {
            display: flex;
            flex-wrap: wrap;
        }

        .chip {
            display: flex;
            align-items: center;
            margin: 5px;
            padding: 5px 10px;
            border-radius: 50px;
            background-color: #f1f1f1;
        }

        .chip span {
            margin-left: 10px;
            cursor: pointer;
        }
    </style>
@endpush

<!-- Signup modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content modal-dialog-centered">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_id" class="form-label">Partner ID:</label>
                        <input type="text" id="edit_id" name="edit_id" class="form-control" disabled>
                    </div>

                    <!-- Name (Owner Name) -->
                    <div class="mb-3">
                        <label for="edit_name" class="form-label">Partner Name (Owner Name):</label>
                        <input class="form-control" type="text" id="name" name="name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Header Image (file upload) -->
                    <div class="mb-3">
                        <label for="edit_header_image" class="form-label">Header Image:</label>
                        <input type="file" id="edit_header_image" name="edit_header_image" accept="image/*">
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="edit_tags" class="form-label">Tags:</label>
                        <div id="tagsContainerEdit" class="chip-container">
                            <!-- Tags will be dynamically added here -->
                        </div>
                        <input type="text" id="tagsInputEdit" class="form-control"
                            placeholder="Type and press ',' to create new tags." data-ub-tag-separator=","
                            >
                        <small class="form-text text-muted">Example tags: Malay food, Western food</small>
                    </div>

                    <!-- Owner ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_owner_id" class="form-label">Shop Name:</label>
                        <select class="form-control" id="edit_owner_id" name="edit_owner_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="101">Owner 1</option>
                            <option value="102">Owner 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    {{-- <!-- Business Hour ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_business_hour_id" class="form-label">Business Hour ID:</label>
                        <select class="form-control" id="edit_business_hour_id" name="edit_business_hour_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="201">Business Hour 1</option>
                            <option value="202">Business Hour 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Address (Example: G1 ,Plaza Siswa) -->
                    <div class="mb-3">
                        <label for="edit_address" class="form-label">Address:</label>
                        <input class="form-control" type="text" id="address" name="address" required
                            placeholder="G1 ,Plaza Siswa, MMU">
                        <small class="form-text text-muted">Example address: G1 ,Plaza Siswa</small>
                    </div>

                    {{-- <!-- Rating ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_rating_id" class="form-label">Rating:</label>
                        <select class="form-control" id="edit_rating_id" name="edit_rating_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="401">Rating 1</option>
                            <option value="402">Rating 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_created" class="form-label">Created Date:</label>
                        <input type="text" id="edit_created" name="edit_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label"> Last Modified:</label>
                        <input type="text" id="edit_modified" name="edit_modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>


            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        var arrEdit = [];
        var counterEdit = 0;
        const tagsInputEdit = document.getElementById('tagsInputEdit');
        const tagsContainerEdit = document.getElementById('tagsContainerEdit');

        tagsInputEdit.addEventListener('keydown', function(e) {
            if (e.key === ',' && this.value.trim() !== '') {
                const tag = this.value.trim();
                arrEdit.push(tag);
                console.log(arrEdit);
                createTag(tag);
                this.value = ""; // Clear the input field after adding the tag
                e.preventDefault(); // Prevent the comma from being added to the input field
            }
        });

        function createTag(tag) {
            const chip = document.createElement('div');
            chip.className = 'chip';
            chip.innerHTML = `
                <span>${tag}</span>
                <span class="closebtn" onclick="removeTag(this)">&times;</span>
            `;

            tagsContainerEdit.appendChild(chip);
            counterEdit++;
        }

        function removeTag(element) {
            tagsContainerEdit.removeChild(element.parentNode);
            arrEdit.splice(counterCreate,1);
        }
    </script>
@endpush
