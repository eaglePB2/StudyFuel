/**
 * Theme: Velonic - Responsive Bootstrap 5 Admin Dashboard
 * Author: Techzaa
 * Module/App: Dashboard
 */

import ApexCharts from 'apexcharts';

! function ($) {
    "use strict";

    var Dashboard = function () {
        this.$body = $("body"),
            this.charts = []
    };


    Dashboard.prototype.initCharts = function () {
        window.Apex = {
            chart: {
                parentHeightOffset: 0,
                toolbar: {
                    show: false
                }
            },
            grid: {
                padding: {
                    left: 0,
                    right: 0
                }
            },
            colors: ["#3e60d5", "#47ad77", "#fa5c7c", "#ffbc00"],
        };

        var colors = ["#3e60d5", "#47ad77", "#fa5c7c", "#ffbc00"];
        var dataColors = $("#revenue-chart").data('colors');
        if (dataColors) {
            colors = dataColors.split(",");
        }

        // --------------------------------------------------
        // Revenue Chart
        // --------------------------------------------------
        var chartDataUrl = $('#revenue-chart').data('url');
        // AJAX request to fetch data from the Laravel backend
        $.ajax({
            url: chartDataUrl,
            method: 'GET',
            dataType: 'json',
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            success: function (response) {
                var chartData = response.series;
                var categories = response.categories;
                var options = {
                    series: chartData,
                    chart: {
                        height: 377,
                        type: 'bar'
                    },
                    plotOptions: {
                        bar: {
                            columnWidth: '60%',
                            horizontal: true,
                        }
                    },
                    stroke: {
                        show: true,
                        width: 2,
                        colors: ['transparent']
                    },
                    dataLabels: {
                        enabled: false
                    },
                    colors: colors,
                    xaxis: {
                        categories: categories,
                        title: {
                            text: 'Amount(RM)'
                        },
                        labels: {
                            formatter: function (val) {
                                if (val > 999) {
                                    return (val / 1000).toFixed(2) + 'k';
                                } else {
                                    return val.toFixed(2);
                                }
                            }
                        }
                    },
                    yaxis: {
                        title: {
                            text: 'Days'
                        },
                        // labels: {
                        //     formatter: function (val) {
                        //         if (val > 999) {
                        //             return (val / 1000).toFixed(2) + 'k';
                        //         } else {
                        //             return val;
                        //         }
                        //     }
                        // }
                    },
                    legend: {
                        offsetY: 7,
                    },
                    grid: {
                        padding: {
                            bottom: 20
                        }
                    },
                    fill: {
                        opacity: 1
                    },
                    tooltip: {
                        y: {
                            formatter: function (val) {
                                if (val > 999) {
                                    return "RM " + val.toFixed(2)
                                } else {
                                    return "RM " + val.toFixed(2)
                                }
                            }
                        }
                    }
                };

                var chart = new ApexCharts(
                    document.querySelector("#revenue-chart"),
                    options
                );

                chart.render();
            },
            error: function (error) {
                console.error('Error fetching data from Laravel backend:', error);
            }
        });



        // --------------------------------------------------
        // Monthly Sales Bar CHART
        //  --------------------------------------------------

        var colors = ["#4489e4"];
        var dataColors = $("#monthly-bar").data('colors');
        if (dataColors) {
            colors = dataColors.split(",");
        }
        var chartDataUrl = $('#monthly-bar').data('url');
        // AJAX request to fetch data from the Laravel backend
        $.ajax({
            url: chartDataUrl,
            method: 'GET',
            dataType: 'json',
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            success: function (response) {
                var chartData = response.series;
                var categories = response.categories;
                var options = {
                    chart: {
                        height: 380,
                        type: 'bar',
                        toolbar: {
                            show: false
                        }
                    },
                    plotOptions: {
                        bar: {
                            horizontal: false,
                        }
                    },
                    dataLabels: {
                        enabled: false
                    },
                    series: chartData,
                    colors: colors,
                    xaxis: {
                        categories: categories,
                        title: {
                            text: 'Months'
                        },
                    },
                    states: {
                        hover: {
                            filter: 'none'
                        }
                    },
                    grid: {
                        borderColor: '#f1f3fa'
                    },
                    yaxis: {
                        title: {
                            text: 'Amount(RM)'
                        },
                        labels: {
                            formatter: function (val) {
                                if (val > 999) {
                                    return (val / 1000).toFixed(2) + 'k';
                                } else {
                                    return val;
                                }
                            }
                        }
                    },
                    tooltip: {
                        y: {
                            formatter: function (val) {
                                if (val > 999) {
                                    return "RM " + val.toFixed(2)
                                } else {
                                    return "RM " + val.toFixed(2)
                                }
                            }
                        }
                    },
                }

                var chart = new ApexCharts(
                    document.querySelector("#monthly-bar"),
                    options
                );

                chart.render();
            },
        });

        // --------------------------------------------------
        // Yearly Sales Area CHART
        // --------------------------------------------------
        var colors = ["#3e60d5", "#47ad77", "#fa5c7c", "#ffbc00"];
        var dataColors = $("#yearly-sales-chart").data('colors');
        if (dataColors) {
            colors = dataColors.split(",");
        }
        var chartDataUrl = $('#yearly-sales-chart').data('url');
        // AJAX request to fetch data from the Laravel backend
        $.ajax({
            url: chartDataUrl,
            method: 'GET',
            dataType: 'json',
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            success: function (response) {
                var chartData = response.series;
                var categories = response.categories;
                var options = {
                    series: chartData,
                    chart: {
                        height: 250,
                        type: 'line',
                        toolbar: {
                            show: false
                        }
                    },
                    colors: colors,

                    stroke: {
                        curve: 'smooth',
                        width: [3, 3]
                    },
                    markers: {
                        size: 3
                    },
                    xaxis: {
                        categories: categories,
                        title: {
                            text: 'Years'
                        },
                    },
                    yaxis: {
                        title: {
                            text: 'Amount(RM)'
                        },
                        labels: {
                            formatter: function (val) {
                                if (val > 999) {
                                    return (val / 1000).toFixed(2) + 'k';
                                } else {
                                    return val;
                                }
                            }
                        }
                    },
                    tooltip: {
                        y: {
                            formatter: function (val) {
                                if (val > 999) {
                                    return "RM " + (val).toFixed(2)
                                } else {
                                    return "RM " + val.toFixed(2)
                                }
                            }
                        }
                    },
                    // legend: {
                    //     show: false
                    // }
                };

                var chart = new ApexCharts(document.querySelector("#yearly-sales-chart"), options);
                chart.render();
            }
        });
    },



        //initializing various components and plugins
        Dashboard.prototype.init = function () {
            var $this = this;

            // init charts
            this.initCharts();
        },

        //init flotchart
        $.Dashboard = new Dashboard, $.Dashboard.Constructor = Dashboard
}(window.jQuery),

    //initializing Dashboard
    function ($) {
        "use strict";
        $(document).ready(function (e) {
            $.Dashboard.init();
        });
    }(window.jQuery);
