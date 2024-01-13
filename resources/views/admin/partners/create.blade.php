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
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo/adminfuel/logo-large-removebg-preview.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="{{ route('partner.store') }}" id="addForm" enctype="multipart/form-data">
                    @csrf

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" value="{{ now() }}" disabled>
                    </div>

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="partner_id" class="form-label">Partner ID:</label>
                        <input type="text" id="partner_id" name="partner_id" class="form-control" value="{{ isset($partner) ? $partner->id + 1 : 1 }}" disabled>
                    </div>

                    <!-- Name (Owner Name) -->
                    <div class="mb-3">
                        <label for="partner_name" class="form-label">Partner Name (Owner Name):</label>
                        <input class="form-control" type="text" id="partner_name" name="partner_name" required placeholder="Michael Zenaty">
                    </div>

                    <!-- Email(Owner Email For Login)-->
                    <div class="mb-3">
                        <label for="email" class="form-label">Partner Email (Owner Email for Login):</label>
                        <input class="form-control" type="email" id="email" name="email" required placeholder="michaelzenaty@gmail.com">
                    </div>

                    <!-- Phone(Owner Phone for contact) -->
                    <div class="mb-3">
                        <label for="phone" class="form-label">Owner Phone:</label>
                        <input class="form-control" type="tel" id="phone" name="phone" minlength="10" maxlength="11" required placeholder="0123456789">
                    </div>

                    <!-- Password -->
                    <div class="mb-3">
                        <label for="password" class="form-label">Partner Password (Owner Default Password for
                            Login):</label>
                        <input class="form-control" type="text" id="password" name="password" disabled placeholder="StudyFuelPartner123" value="StudyFuelPartner123">
                    </div>

                    <!-- Partner Image (file upload) -->
                    <div class="mb-3">
                        <label for="partner_image" class="form-label">Shop Image(Partner):</label>
                        <img id="partner_image_preview" src="{{asset('images/default/Ecommerce-Shop-icon.png')}}" alt="preview image" style="max-width: 100px; max-height: 100px;" class="d-flex mx-auto mb-1">
                        <input class="form-control" type="file" id="partner_image" name="partner_image" accept="image/*">
                        <small class="form-text text-muted">*Image size should less than 350 KB.</small>
                        <br><small class="form-text text-muted">*Square size image is more suitable.</small>
                    </div>


                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tagsInput" class="form-label">Tags:</label>
                        <div id="tagsContainer" class="chip-container">
                            <!-- Tags will be dynamically added here -->
                        </div>
                        <input type="text" id="tagsInput" class="form-control" placeholder="Type and press ',' to create new tags." data-ub-tag-separator=",">
                        <small class="form-text text-muted">Example: Malay food, Western food</small>
                    </div>

                    <!-- Shop Name -->
                    <div class="mb-3">
                        <label for="shop_name" class="form-label">Shop Name:</label>
                        <input class="form-control" type="text" id="shop_name" name="shop_name" required placeholder="Michael's Cafe">
                    </div>

                    <!-- Shop Email -->
                    <div class="mb-3">
                        <label for="shop_email" class="form-label">Shop Email:</label>
                        <input class="form-control" type="email" id="shop_email" name="shop_email" required placeholder="michaelcafe@gmail.com">
                    </div>

                    <!-- Shop Phone(Business Contact No)-->
                    <div class="mb-3">
                        <label for="shop_phone" class="form-label">Business Contact No(Shop Phone):</label>
                        <input class="form-control" type="tel" id="shop_phone" name="shop_phone" minlength="10" maxlength="11" required placeholder="0123456789">
                    </div>

                    <!-- Address (Example: G1 ,Plaza Siswa) -->
                    <div class="mb-3">
                        <label for="address" class="form-label">Address:</label>
                        <input class="form-control" type="text" id="address" name="address" required placeholder="G1 ,Plaza Siswa, MMU">
                        <small class="form-text text-muted">Example address: G1, Plaza Siswa, MMU</small>
                    </div>

                    <!-- Business Hour -->
                    <div class="mb-3">
                        <label class="form-label">Business Hour:</label>
                        <div class="row">
                            <div class="col-md-6">
                                <div class="input-group" id="business_start_time">
                                    <input class="form-control" type="time" id="business_start_time" name="business_start_time" required placeholder="Start Time" value="08:00" disabled>
                                </div>
                                <small class="form-text text-muted"></small>
                            </div>
                            <div class="col-md-6">
                                <div class="input-group" id="business_end_time">
                                    <input class="form-control" type="time" id="business_end_time" name="business_end_time" required placeholder="End Time" value="18:00" disabled>
                                </div>
                            </div>
                            {{-- <small class="form-text text-muted" style="color: red;">*Please click the clock to set
                                time.</small> --}}
                            <small class="form-text text-muted">Default business hour: 8:00 AM - 6:00 PM</small>
                        </div>
                    </div>

                    <!-- Rest Time -->
                    <div class="mb-3">
                        <label class="form-label">Rest Time:</label>
                        <div class="row">
                            <div class="col-md-6">
                                <div class="input-group" id="rest_start_time">
                                    <input class="form-control" type="time" id="rest_start_time" name="rest_start_time" required placeholder="Start Time" value="14:00" disabled>
                                </div>
                                <small class="form-text text-muted"></small>
                            </div>
                            <div class="col-md-6">
                                <div class="input-group" id="rest_end_time">
                                    <input class="form-control" type="time" id="rest_end_time" name="rest_end_time" required placeholder="End Time" value="15:00" disabled>
                                </div>
                            </div>
                            <small class="form-text text-muted">Default rest hour: 2:00 PM - 3:00 PM</small>
                            <small class="form-text text-muted">*Rest Hour can based on partner's choice to activate or not.</small>
                        </div>
                    </div>

                    <!--Business Day -->
                    <div class="mb-3">
                        <label class="form-label">Business Day:</label>
                        <div id="BusinessDay">
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_sunday" name="is_sunday" value="0" disabled>
                                <label class="form-check-label" for="is_sunday">Sunday</label>
                            </div>
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_monday" name="is_monday" value="0" disabled>
                                <label class="form-check-label" for="is_monday">Monday</label>
                            </div>
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_tuesday" name="is_tuesday" value="0" disabled>
                                <label class="form-check-label" for="is_tuesday">Tuesday</label>
                            </div>
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_wednesday" name="is_wednesday" value="0" disabled>
                                <label class="form-check-label" for="is_wednesday">Wednesday</label>
                            </div>
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_thursday" name="is_thursday" value="0" disabled>
                                <label class="form-check-label" for="is_thursday">Thursday</label>
                            </div>
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_friday" name="is_friday" value="0" disabled>
                                <label class="form-check-label" for="is_friday">Friday</label>
                            </div>
                            <div class="form-check form-check-inline">
                                <input class="form-check-input" type="checkbox" id="is_saturday" name="is_saturday" value="0" disabled>
                                <label class="form-check-label" for="is_saturday">Saturday</label>
                            </div>
                        </div>
                        <small class="form-text text-muted">Default business day: all will be not selected <br>Please let the Partner(Shop) to decide itself in Partner APP.</small>
                    </div>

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
                // console.log(arrCreate);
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

                // Get the file input element
                var fileInput = $('#partner_image')[0];
                // to base64
                var file = fileInput.files[0];
                var reader = new FileReader();

                // Join the array into a string
                var tagsString = tagsArray.join('&');
                var form = $(this).serialize() + '&' + tagsString;
                var url = $(this).attr('action');

                if (fileInput.files.length > 0) {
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

                                // console.log(form);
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
                                            errorMessages ?
                                            errorMessages.join('<br>') :
                                            'Unknown error';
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
                } else {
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

                            // console.log(form);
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
                                        errorMessages ?
                                        errorMessages.join('<br>') :
                                        'Unknown error';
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
                }
            });
        });
    </script>
@endpush

@push('script')
    <script>
        partner_image.onchange = evt => {
            const [file] = partner_image.files
            if (file) {
                partner_image_preview.src = URL.createObjectURL(file)
            }
        }
    </script>
@endpush
