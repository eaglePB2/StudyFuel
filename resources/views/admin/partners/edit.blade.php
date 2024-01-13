@push('css')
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

<!--Modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog  modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo/adminfuel/logo-large-removebg-preview.png') }}" height="128px"></span>
                </div>
                <form class="ps-3 pe-3" action="" id="editForm" enctype="multipart/form-data">
                    @csrf
                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="id" class="form-label">Partner ID:</label>
                        <input type="text" id="id" name="id" class="form-control" disabled>
                    </div>

                    <!-- Name (Owner Name) -->
                    <div class="mb-3">
                        <label for="edit_partner_name" class="form-label">Partner Name (Owner Name):</label>
                        <input class="form-control" type="text" id="edit_partner_name" name="partner_name" required placeholder="Michael Zenaty">
                        <div class="invalid-feedback">Please Enter the Owner Name!</div>
                    </div>
                    <!-- Email(Owner Email For Login)-->
                    <div class="mb-3">
                        <label for="edit_email" class="form-label">Partner Email (Owner Email for Login):</label>
                        <input class="form-control" type="email" id="edit_email" name="email" required placeholder="Michael Zenaty">
                        <div class="invalid-feedback">Please Enter the Owner Email!</div>
                    </div>

                    <!-- Phone -->
                    <div class="mb-3">
                        <label for="edit_phone" class="form-label">Phone:</label>
                        <input class="form-control" type="tel" id="edit_phone" name="phone" minlength="10" maxlength="11" required placeholder="0123456789">
                    </div>

                    <!-- Partner Image (file upload) -->
                    <div class="mb-3">
                        <label for="edit_partner_image" class="form-label">Shop Image(Partner):</label>
                        <img id="edit_partner_image_preview" alt="preview image" style="max-width: 100px; max-height: 100px;" class="d-flex mx-auto mb-1">
                        <input class="form-control" type="file" id="edit_partner_image" name="partner_image" accept="image/*">
                        <small class="form-text text-muted">*Image size should less than 350 KB.</small>
                        <br><small class="form-text text-muted">*Square size image is more suitable.</small>
                        <div class="invalid-feedback">Example invalid form file feedback</div>
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tagsInputEdit" class="form-label">Tags:</label>
                        <div id="tagsContainerEdit" class="chip-container">
                            <!-- Tags will be dynamically added here -->
                        </div>
                        <input type="text" id="tagsInputEdit" class="form-control" placeholder="Type and press ',' to create new tags." data-ub-tag-separator=",">
                        <small class="form-text text-muted">Example: Malay food, Western food</small>
                    </div>

                    <!-- Shop Name -->
                    <div class="mb-3">
                        <label for="edit_shop_name" class="form-label">Shop Name:</label>
                        <input class="form-control" type="text" id="edit_shop_name" name="shop_name" required placeholder="Michael's Cafe">
                        <div class="invalid-feedback">Please Enter the Shop Name!</div>
                    </div>

                    <!-- Shop Email -->
                    <div class="mb-3">
                        <label for="edit_shop_email" class="form-label">Shop Email:</label>
                        <input class="form-control" type="email" id="edit_shop_email" name="shop_email" required placeholder="michael@ixora.com">
                    </div>

                    <!-- Shop Phone -->
                    <div class="mb-3">
                        <label for="edit_shop_phone" class="form-label">Business Contact No(Shop Phone):</label>
                        <input class="form-control" type="tel" id="edit_shop_phone" name="shop_phone" minlength="10" maxlength="11" required placeholder="0123456789">
                    </div>

                    <!-- Address (Example: G1, Plaza Siswa) -->
                    <div class="mb-3">
                        <label for="edit_address" class="form-label">Address:</label>
                        <input class="form-control" type="text" id="edit_address" name="address" required placeholder="G1, Plaza Siswa, MMU">
                        <small class="form-text text-muted">Example address: G1, Plaza Siswa, MMU</small>
                    </div>

                    <!-- Business Hour -->
                    <div class="mb-3">
                        <label class="form-label">Business Hour:</label>
                        <div class="row">
                            <div class="col-md-6">
                                <div class="input-group" id="business_start_time">
                                    <input class="form-control" type="time" id="edit_business_start_time" name="business_start_time" required placeholder="Start Time" value="08:00">
                                </div>
                                <small class="form-text text-muted"></small>
                            </div>
                            <div class="col-md-6">
                                <div class="input-group" id="business_end_time">
                                    <input class="form-control" type="time" id="edit_business_end_time" name="business_end_time" required placeholder="End Time" value="18:00">
                                </div>
                            </div>
                            <small class="form-text text-muted" style="color: red;">*Please click the clock to set
                                time.</small>
                            <small class="form-text text-muted">Example business hour: 8:00 AM - 6:00 PM</small>
                        </div>
                    </div>

                    @foreach ($partner->resthour as $resthour)
                        @if ($resthour->is_break == 1)
                            <!-- Rest Time -->
                            <div class="mb-3">
                                <label class="form-label">Rest Time:</label>
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="input-group" id="rest_start_time">
                                            <input class="form-control" type="time" id="edit_rest_start_time" name="rest_start_time" required placeholder="Start Time" value="14:00">
                                        </div>
                                        <small class="form-text text-muted"></small>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="input-group" id="rest_end_time">
                                            <input class="form-control" type="time" id="edit_rest_end_time" name="rest_end_time" required placeholder="End Time" value="15:00">
                                        </div>
                                    </div>
                                    <small class="form-text text-muted" style="color: red;">*Please click the clock to set
                                        time.</small>
                                    <small class="form-text text-muted">Example rest hour: 2:00 PM - 3:00 PM</small>
                                </div>
                            </div>
                        @endif
                        @endforeach

                        {{-- <!-- Rating ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_edit_rating_id" class="form-label">Rating:</label>
                        <select class="form-control" id="edit_rating_id" name="edit_rating_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="401">Rating 1</option>
                            <option value="402">Rating 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                        <!-- Modified (disabled, cannot edit) -->
                        <div class="mb-3">
                            <label for="modified" class="form-label"> Last Modified:</label>
                            <input type="text" id="modified" name="modified" class="form-control" disabled>
                        </div>

                        <!--Business Day -->
                        <div class="mb-3">
                            <label class="form-label">Business Day :</label>
                            <div id="BusinessDay">
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_sunday" name="is_sunday" value="1">
                                    <label class="form-check-label" for="edit_is_sunday">Sunday</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_monday" name="is_monday" value="1">
                                    <label class="form-check-label" for="edit_is_monday">Monday</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_tuesday" name="is_tuesday" value="1">
                                    <label class="form-check-label" for="edit_is_tuesday">Tuesday</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_wednesday" name="is_wednesday" value="1">
                                    <label class="form-check-label" for="edit_is_wednesday">Wednesday</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_thursday" name="is_thursday" value="1">
                                    <label class="form-check-label" for="edit_is_thursday">Thursday</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_friday" name="is_friday" value="1">
                                    <label class="form-check-label" for="edit_is_friday">Friday</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="checkbox" id="edit_is_saturday" name="is_saturday" value="1">
                                    <label class="form-check-label" for="edit_is_saturday">Saturday</label>
                                </div>
                            </div>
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
        let ajaxRequestEdit;
        const tagsInputEdit = document.getElementById('tagsInputEdit');
        const tagsContainerEdit = document.getElementById('tagsContainerEdit');

        tagsInputEdit.addEventListener('keydown', function(e) {
            if (e.key === ',' && this.value.trim() !== '') {
                const tag = this.value.trim();
                arrEdit.push(tag);
                //debug
                // console.log(arrEdit);
                createTag(tag);
                this.value = ""; // Clear the input field after adding the tag
                e.preventDefault(); // Prevent the comma from being added to the input field
            }
        });

        function createInitTag(tag) {
            const chip = document.createElement('div');
            chip.className = 'chip';
            chip.innerHTML = `
                <span>${tag}</span>
                <span class="closebtn" onclick="removeTag(this)">&times;</span>
            `;
            tagsContainerEdit.appendChild(chip);
            counterEdit++;
            //debug
            // console.log("counter: " + counterEdit);
        }

        // Create tag with index
        function createTag(tag, index) {
            const chip = document.createElement('div');
            chip.className = 'chip';
            chip.innerHTML = `
        <span>${tag}</span>
        <span class="closebtn" onclick="removeTag(this)">&times;</span>
    `;
            tagsContainerEdit.appendChild(chip);
            //debug
            // console.log("array of tag : " + index);
        }


        // Remove tag using the correct index
        function removeTag(element) {
            var chip = element.parentNode;

            // Find the index of the chip within its parent
            var index = 0;
            while ((chip = chip.previousElementSibling) !== null) {
                index++;
            }

            tagsContainerEdit.removeChild(element.parentNode);
            arrEdit.splice(index, 1);
            //debug
            // console.log(arrEdit);
        }


        $(document).ready(function() {
            $('#editForm').on('submit', function(e) {
                e.preventDefault();

                // Create an array of serialized tags
                var tagsArray = arrEdit.map(function(tag) {
                    return 'tags[]=' + encodeURIComponent(tag);
                });

                // Get the file input element
                var fileInput = $('#edit_partner_image')[0];
                // to base64
                var file = fileInput.files[0];
                var reader = new FileReader();

                // Join the array into a string
                var tagsString = tagsArray.join('&');
                // var tagsJson = JSON.stringify(arrCreate);
                var form = $(this).serialize() + '&' + tagsString;
                var url = $(this).attr('action');

                //if no image selected direct submit form
                if (file == null || file == undefined || file == "") {
                    Swal.fire({
                        // icon: 'info',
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
                            ajaxRequestEdit = $.ajax({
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
                                            text: response
                                                .success,
                                            timer: 30000,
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
                                    const errorMessages = xhr.responseJSON
                                        .errors;
                                    const formattedErrorMessages =
                                        errorMessages ? errorMessages.join(
                                            '<br>') : 'Unknown error';
                                    Swal.fire({
                                        icon: 'error',
                                        title: 'Error!',
                                        html: formattedErrorMessages,
                                        timer: 30000,
                                        showCloseButton: true,
                                    });
                                }
                            });

                        },
                    });
                } else {
                    reader.onload = function(e) {
                        base64String = e.target.result;
                        form += '&base64String=' + encodeURIComponent(base64String);

                        Swal.fire({
                            // icon: 'info',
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
                                ajaxRequestEdit = $.ajax({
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
                                                text: response
                                                    .success,
                                                timer: 30000,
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
                                        const errorMessages = xhr.responseJSON
                                            .errors;
                                        const formattedErrorMessages =
                                            errorMessages ? errorMessages.join(
                                                '<br>') : 'Unknown error';
                                        Swal.fire({
                                            icon: 'error',
                                            title: 'Error!',
                                            html: formattedErrorMessages,
                                            timer: 30000,
                                            showCloseButton: true,
                                        });
                                    }
                                });

                            },
                        });
                    };
                    reader.readAsDataURL(file);
                }
            });
        });
    </script>
@endpush

@push('script')
    <script>
        edit_partner_image.onchange = evt => {
            const [file] = edit_partner_image.files
            if (file) {
                edit_partner_image_preview.src = URL.createObjectURL(file)
            }
        }
    </script>
@endpush
