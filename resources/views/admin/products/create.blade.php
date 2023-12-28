<!-- Create Product modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="{{ route('product.store') }}" id="addForm"
                    enctype="multipart/form-data">

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control"
                            value="{{ now() }}" disabled>
                    </div>

                    <!-- Product ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="product_id" class="form-label">Product ID:</label>
                        <input type="text" id="product_id" name="product_id" class="form-control" disabled>
                    </div>

                    <!-- Partner ID (select box) -->
                    {{-- <div class="mb-3">
                        <label for="partner_id" class="form-label">Partner ID:</label>
                        <input type="text" id="partner_id" name="partner_id" class="form-control" value="{{ $partner->id + 1 }}" disabled>
                    </div> --}}

                    <!-- Partner Name -->
                    <div class="mb-3">
                        <label for="partner_name" class="form-label">Partner Name:</label>
                        <input class="form-control" type="text" id="partner_name" name="partner_name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tags" class="form-label">Tags:</label>
                        <div id="tagsContainer" class="chip-container">
                            <!-- Tags will be dynamically added here -->
                        </div>
                        <input type="text" id="tagsInput" class="form-control"
                            placeholder="Type and press ',' to create new tags." data-ub-tag-separator=",">
                        <small class="form-text text-muted">Example: Malay food, Western food</small>
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="description" class="form-label">Description:</label>
                        <textarea class="form-control" id="description" name="description" rows="3"></textarea>
                    </div>

                    <!-- Price -->
                    <div class="mb-3">
                        <label for="price" class="form-label">Price:</label>
                        <input class="form-control" type="text" id="price" name="price" required>
                    </div>

                    <!-- Capsule Image (file upload) -->
                    <div class="mb-3">
                        <label for="capsule_image" class="form-label">Capsule Image:</label>
                        <input type="file" id="capsule_image" name="capsule_image" accept="image/*" required>
                    </div>

                    <!-- Offer ID -->
                    <div class="mb-3">
                        <label for="offer_id" class="form-label">Offer ID:</label>
                        <input class="form-control" type="text" id="offer_id" name="offer_id" required>
                    </div>

                    <!-- Duration -->
                    <div class="mb-3">
                        <label for="duration" class="form-label">Duration:</label>
                        <input class="form-control" type="text" id="duration" name="duration" required>
                    </div>

                    <!-- Status -->
                    <div class="mb-3">
                        <label for="product_status_id" class="form-label">Status:</label>
                        <select class="form-control" id="product_status_id" name="product_status_id" required>
                            <!-- Adjust the values based on your application -->
                            <option value="1">Active</option>
                            <option value="2">Inactive</option>
                        </select>
                    </div>

                    {{-- <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div> --}}

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        let ajaxRequestCreate;
        var arrCreate = [];
        var counterCreate = 0;
        const tagsInput = document.getElementById('tagsInput');
        const tagsContainer = document.getElementById('tagsContainer');

        tagsInput.addEventListener('keydown', function(e) {
            if (e.key === ',' && this.value.trim() !== '') {
                const tag = this.value.trim();
                arrCreate.push(tag);
                createTagC(tag);
                this.value = ""; // Clear the input field after adding the tag
                e.preventDefault();
            }
        });

        function createTagC(tag) {
            const chipC = document.createElement('div');
            chipC.className = 'chip';
            chipC.innerHTML = `
                <span>${tag}</span>
                <span class="closebtn" onclick="removeTagC(this, ${counterCreate})">&times;</span>
            `;
            tagsContainer.appendChild(chipC);
            counterCreate++;
        }

        function removeTagC(element, counterCreate) {
            tagsContainer.removeChild(element.parentNode);
            arrCreate.splice(counterCreate, 1);

            // Check if there are no more tags, reset arrCreate to an empty array
            if (tagsContainer.childElementCount === 0) {
                arrCreate = [];
            }
        }

        $(document).ready(function() {
            $('#addForm').on('submit', function(e) {
                e.preventDefault();

                // Create an array of serialized tags
                var tagsArray = arrCreate.map(function(tag) {
                    return 'tags[]=' + encodeURIComponent(tag);
                });

                // Join the array into a string
                var tagsString = tagsArray.join('&');
                var form = $(this).serialize() + '&' + tagsString;
                var url = $(this).attr('action');

                Swal.fire({
                    title: 'Processing...',
                    text: 'Please wait while we are processing your request.',
                    showCloseButton: false,
                    showCancelButton: false,
                    showConfirmButton: false, // Hide the OK button
                    allowOutsideClick: false,
                    allowEscapeKey: false,
                    allowEnterKey: false,
                    timerProgressBar: true,
                    willOpen: () => {
                        Swal.showLoading();
                        // Make the AJAX request
                        ajaxRequestCreate = $.ajax({
                            type: 'POST',
                            url: url,
                            data: form,
                            dataType: 'json',
                            success: function(response) {
                                if (response.success) {
                                    // Close the loading Swal.fire
                                    Swal.close();

                                    // Display a success SweetAlert2 notification
                                    Swal.fire({
                                        icon: 'success',
                                        title: 'Success!',
                                        text: response.success,
                                        showCloseButton: true,
                                        timer: 5000,
                                    }).then((result) => {
                                        // Reload the page
                                        location.reload();
                                    });
                                }
                            },
                            error: function(xhr, status, error) {
                                // Close the loading Swal.fire
                                Swal.close();

                                // Handle error and show SweetAlert2 message with all error messages
                                const errorMessages = xhr.responseJSON.errors;
                                const formattedErrorMessages = errorMessages ?
                                    errorMessages.join('<br>') : 'Unknown error';
                                Swal.fire({
                                    icon: 'error',
                                    title: 'Error!',
                                    html: formattedErrorMessages,
                                    timer: 5000,
                                    showCloseButton: true,
                                });
                            }
                        });
                    },
                });
            });
        });
    </script>
@endpush
